import csv
import os
import time
from pathlib import Path
from pyspark.sql import SparkSession, functions as F
from pyspark.ml import Pipeline
from pyspark.ml.feature import StringIndexer, OneHotEncoder, VectorAssembler, StandardScaler
from pyspark.ml.classification import LogisticRegression, RandomForestClassifier
from pyspark.ml.evaluation import BinaryClassificationEvaluator, MulticlassClassificationEvaluator

BASE = Path(__file__).resolve().parents[1]
RES = BASE / "resultados"
INTERP = BASE / "interpretacion"
RES.mkdir(exist_ok=True)
INTERP.mkdir(exist_ok=True)

PG_HOST = os.getenv("PGHOST", "localhost")
PG_PORT = os.getenv("PGPORT", "5432")
PG_DB = os.getenv("PGDATABASE", "covid20a23sedi")
PG_USER = os.getenv("PGUSER", "postgres")
PG_PASS = os.environ["PGPASSWORD"]
JDBC_URL = f"jdbc:postgresql://{PG_HOST}:{PG_PORT}/{PG_DB}"

def crear_spark(app_name):
    builder = (
        SparkSession.builder
        .master(os.getenv("SPARK_MASTER", "local[*]"))
        .appName(app_name)
        .config("spark.driver.memory", "6g")
        .config("spark.sql.shuffle.partitions", "16")
    )
    pg_jar = Path.home() / ".ivy2" / "jars" / "org.postgresql_postgresql-42.7.4.jar"
    if pg_jar.exists():
        builder = builder.config("spark.jars", str(pg_jar))
    else:
        builder = builder.config("spark.jars.packages", "org.postgresql:postgresql:42.7.4")
    spark = builder.getOrCreate()
    spark.sparkContext.setLogLevel("ERROR")
    return spark

spark = crear_spark("P5_ML_Cubos_COVID")

t0 = time.perf_counter()
raw = (
    spark.read.format("jdbc")
    .option("url", JDBC_URL)
    .option("dbtable", "p5_ml.vw_dataset_ml")
    .option("user", PG_USER)
    .option("password", PG_PASS)
    .option("driver", "org.postgresql.Driver")
    .option("partitionColumn", "entidad_res")
    .option("lowerBound", "1")
    .option("upperBound", "32")
    .option("numPartitions", "8")
    .load()
)

comorbs = [
    "neumonia", "diabetes", "obesidad", "hipertension", "epoc",
    "asma", "inmusupr", "cardiovascular", "renal_cronica", "tabaquismo"
]

df = (
    raw
    .filter(F.col("edad").isNotNull() & F.col("hospitalizado").isNotNull())
    .withColumn("entidad_str", F.coalesce(F.col("entidad_res").cast("string"), F.lit("99")))
    .withColumn("anio_str", F.col("anio").cast("string"))
    .withColumn("mes_str", F.col("mes").cast("string"))
    .withColumn("edad_num", F.col("edad").cast("double"))
    .withColumn("label", F.col("hospitalizado").cast("double"))
    .fillna(0, subset=comorbs)
    .fillna({"sexo_cat": "NO_ESPECIFICADO", "nombre_entidad": "NO ESPECIFICADO"})
)

train_raw, test_df = df.randomSplit([0.8, 0.2], seed=42)

conteos = {r["label"]: r["count"] for r in train_raw.groupBy("label").count().collect()}
n_train = sum(conteos.values())
w0 = n_train / (2.0 * conteos[0.0])
w1 = n_train / (2.0 * conteos[1.0])
train_df = train_raw.withColumn(
    "peso_clase", F.when(F.col("label") == 1.0, F.lit(w1)).otherwise(F.lit(w0))
).cache()
test_df = test_df.cache()

n_test = test_df.count()
_ = train_df.count()
print(f"Dataset ML listo en {time.perf_counter() - t0:.2f} s | Train: {n_train:,} | Test: {n_test:,}")
print(f"Pesos balanceados -> Ambulatorio (0): {w0:.3f} | Hospitalizado (1): {w1:.3f}\n")

experimentos = [
    (
        "Cubo_1_2D_Tiempo_Edad",
        "LogisticRegression",
        ["anio_str", "mes_str"],
        ["edad_num"],
        LogisticRegression(featuresCol="features", labelCol="label", weightCol="peso_clase", maxIter=30, regParam=0.01),
    ),
    (
        "Cubo_2_2D_Geografia_Edad",
        "LogisticRegression",
        ["entidad_str"],
        ["edad_num"],
        LogisticRegression(featuresCol="features", labelCol="label", weightCol="peso_clase", maxIter=30, regParam=0.01),
    ),
    (
        "Cubo_3_3D_Lattice_P4",
        "LogisticRegression",
        ["entidad_str", "anio_str", "mes_str"],
        ["edad_num"],
        LogisticRegression(featuresCol="features", labelCol="label", weightCol="peso_clase", maxIter=30, regParam=0.01),
    ),
    (
        "Cubo_4_3D_Enriquecido_Clinico",
        "LogisticRegression",
        ["entidad_str", "anio_str", "mes_str", "sexo_cat"],
        ["edad_num"] + comorbs,
        LogisticRegression(featuresCol="features", labelCol="label", weightCol="peso_clase", maxIter=30, regParam=0.01),
    ),
    (
        "Cubo_4_3D_Enriquecido_Clinico",
        "RandomForest",
        ["entidad_str", "anio_str", "mes_str", "sexo_cat"],
        ["edad_num"] + comorbs,
        RandomForestClassifier(featuresCol="features", labelCol="label", weightCol="peso_clase", numTrees=20, maxDepth=6, seed=42),
    ),
]

auc_eval = BinaryClassificationEvaluator(labelCol="label", rawPredictionCol="rawPrediction", metricName="areaUnderROC")
f1w_eval = MulticlassClassificationEvaluator(labelCol="label", predictionCol="prediction", metricName="f1")

resultados_metricas = []
resultados_confusion = []
mejor_f1 = -1.0
mejor_pred_df = None
mejor_nombre = ""

for cubo, algoritmo, cat_cols, num_cols, clf in experimentos:
    t_exp = time.perf_counter()
    stages = []
    ohe_out = []
    for c in cat_cols:
        idx_col = f"{c}_idx"
        vec_col = f"{c}_ohe"
        stages.append(StringIndexer(inputCol=c, outputCol=idx_col, handleInvalid="keep"))
        stages.append(OneHotEncoder(inputCol=idx_col, outputCol=vec_col, handleInvalid="keep"))
        ohe_out.append(vec_col)

    stages.append(VectorAssembler(inputCols=ohe_out + num_cols, outputCol="features_raw", handleInvalid="skip"))
    stages.append(StandardScaler(inputCol="features_raw", outputCol="features", withMean=False, withStd=True))
    stages.append(clf)

    modelo = Pipeline(stages=stages).fit(train_df)
    preds = modelo.transform(test_df).cache()

    cm_rows = preds.groupBy("label", "prediction").count().collect()
    cm = {(int(r["label"]), int(r["prediction"])): int(r["count"]) for r in cm_rows}
    tn = cm.get((0, 0), 0)
    fp = cm.get((0, 1), 0)
    fn = cm.get((1, 0), 0)
    tp = cm.get((1, 1), 0)
    tot = tn + fp + fn + tp

    acc = (tp + tn) / tot if tot else 0.0
    prec_hosp = tp / (tp + fp) if (tp + fp) else 0.0
    rec_hosp = tp / (tp + fn) if (tp + fn) else 0.0
    f1_hosp = (2 * prec_hosp * rec_hosp / (prec_hosp + rec_hosp)) if (prec_hosp + rec_hosp) else 0.0
    f1_weighted = float(f1w_eval.evaluate(preds))
    auc_roc = float(auc_eval.evaluate(preds))
    t_total = round(time.perf_counter() - t_exp, 2)

    resultados_metricas.append((
        cubo, algoritmo, len(cat_cols) + len(num_cols),
        round(acc, 4), round(prec_hosp, 4), round(rec_hosp, 4),
        round(f1_hosp, 4), round(f1_weighted, 4), round(auc_roc, 4), t_total
    ))
    resultados_confusion.append((cubo, algoritmo, tn, fp, fn, tp))

    print(
        f"{cubo:<30} | {algoritmo:<18} | Acc={acc:.4f} | Prec(H)={prec_hosp:.4f} | "
        f"Rec(H)={rec_hosp:.4f} | F1(H)={f1_hosp:.4f} | F1w={f1_weighted:.4f} | AUC={auc_roc:.4f} | {t_total}s"
    )

    if f1_hosp > mejor_f1:
        mejor_f1 = f1_hosp
        mejor_nombre = f"{cubo} ({algoritmo})"
        if mejor_pred_df is not None:
            mejor_pred_df.unpersist()
        mejor_pred_df = preds
    else:
        preds.unpersist()

print(f"\n>>> MEJOR MODELO POR F1 (Hospitalizado): {mejor_nombre} (F1={mejor_f1:.4f})")

pred_entidad = (
    mejor_pred_df
    .groupBy("entidad_res", "nombre_entidad")
    .agg(
        F.count("*").alias("casos_test"),
        F.sum(F.col("label").cast("int")).alias("hospitalizados_reales"),
        F.sum(F.col("prediction").cast("int")).alias("hospitalizados_predichos"),
        F.round(100.0 * F.avg(F.when(F.col("label") == F.col("prediction"), 1.0).otherwise(0.0)), 2).alias("accuracy_pct"),
    )
    .orderBy(F.desc("hospitalizados_reales"))
)

p_met = RES / "metricas_modelos.csv"
p_cm = RES / "matriz_confusion.csv"
p_ent = RES / "predicciones_por_entidad.csv"

with open(p_met, "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(["cubo", "algoritmo", "num_variables", "accuracy", "precision_hosp", "recall_hosp", "f1_hosp", "f1_weighted", "auc_roc", "tiempo_segundos"])
    w.writerows(resultados_metricas)

with open(p_cm, "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(["cubo", "algoritmo", "tn_amb_ok", "fp_falsa_alerta", "fn_hosp_perdido", "tp_hosp_ok"])
    w.writerows(resultados_confusion)

ent_rows = pred_entidad.collect()
with open(p_ent, "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(["entidad_res", "nombre_entidad", "casos_test", "hospitalizados_reales", "hospitalizados_predichos", "accuracy_pct"])
    for r in ent_rows:
        w.writerow([r["entidad_res"], r["nombre_entidad"], r["casos_test"], r["hospitalizados_reales"], r["hospitalizados_predichos"], r["accuracy_pct"]])

# Subir tablas a PostgreSQL via Spark JDBC (100% JVM)
jdbc_opts = {
    "url": JDBC_URL,
    "user": PG_USER,
    "password": PG_PASS,
    "driver": "org.postgresql.Driver",
}

def subir_csv_jdbc(ruta_csv, tabla):
    (
        spark.read.option("header", "true").option("inferSchema", "true")
        .csv(str(ruta_csv))
        .write.format("jdbc")
        .options(**jdbc_opts, dbtable=tabla)
        .mode("overwrite")
        .save()
    )

subir_csv_jdbc(p_met, "p5_ml.metricas_modelos")
subir_csv_jdbc(p_cm, "p5_ml.matriz_confusion")
pred_entidad.write.format("jdbc").options(**jdbc_opts, dbtable="p5_ml.predicciones_por_entidad").mode("overwrite").save()

tabla_m = "\n".join([
    f"| {c} | {a} | {acc:.4f} | {p:.4f} | {rec:.4f} | {f1h:.4f} | {f1w:.4f} | {auc:.4f} | {t}s |"
    for c, a, _, acc, p, rec, f1h, f1w, auc, t in resultados_metricas
])
prompt_ml = f"""Actua como científico de datos especialista en vigilancia epidemiológica. Evalúa estos resultados de clasificación binaria en Apache Spark MLlib (predecir hospitalización COVID-19, 80% entrenamiento = {n_train:,}, 20% prueba = {n_test:,}):

| Cubo | Algoritmo | Accuracy | Precision (Hosp) | Recall (Hosp) | F1 (Hosp) | F1 Weighted | AUC-ROC | Tiempo |
|---|---|---:|---:|---:|---:|---:|---:|---:|
{tabla_m}

Responde de forma técnica y estructurada para la sección de conclusiones:
1. ¿Qué cubo produjo el mejor modelo y qué dimensión fue la más útil?
2. ¿Por qué en vigilancia epidemiológica conviene priorizar Recall y AUC-ROC sobre Accuracy cuando las clases están desbalanceadas?
3. ¿Qué descubrimiento aportó el modelo que no era visible directamente en la lattice OLAP de 3 dimensiones?
4. ¿Cómo integrarías este modelo dentro de un sistema de vigilancia epidemiológica real y conectado a un LLM?
"""
(INTERP / "prompt_llm_modelos.txt").write_text(prompt_ml, encoding="utf-8")

print("OK -> Tablas escritas en PostgreSQL: p5_ml.metricas_modelos, p5_ml.matriz_confusion, p5_ml.predicciones_por_entidad")
print("OK -> Prompt LLM guardado en: interpretacion/prompt_llm_modelos.txt")
spark.stop()