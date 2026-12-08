import csv
import os
import time
from pathlib import Path
from pyspark.sql import SparkSession, functions as F
from pyspark.ml.feature import VectorAssembler
from pyspark.ml.stat import Correlation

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

spark = crear_spark("P5_Correlaciones_COVID")
tiempos = []

# 1. Lectura distribuida desde PostgreSQL
t0 = time.perf_counter()
df = (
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
    .cache()
)
total_filas = df.count()
t_carga = round(time.perf_counter() - t0, 3)
tiempos.append(("carga_jdbc_postgresql", total_filas, t_carga))
print(f"[1/3] Carga JDBC completa: {total_filas:,} filas en {t_carga} s")

resumen = df.agg(
    F.sum("hospitalizado").alias("hosp"),
    F.sum("defuncion").alias("defs"),
).collect()[0]
pct_hosp = 100.0 * resumen["hosp"] / total_filas
pct_def = 100.0 * resumen["defs"] / total_filas
print(
    f"      Hospitalizados: {resumen['hosp']:,} ({pct_hosp:.2f}%) | "
    f"Defunciones: {resumen['defs']:,} ({pct_def:.2f}%)"
)

# 2. Correlaciones de Pearson por pares en Spark
pares = [
    ("edad", "hospitalizado"),
    ("edad", "defuncion"),
    ("edad", "neumonia"),
    ("neumonia", "hospitalizado"),
    ("neumonia", "defuncion"),
    ("diabetes", "hospitalizado"),
    ("diabetes", "defuncion"),
    ("obesidad", "hospitalizado"),
    ("obesidad", "defuncion"),
    ("hipertension", "hospitalizado"),
    ("hipertension", "defuncion"),
    ("renal_cronica", "hospitalizado"),
    ("renal_cronica", "defuncion"),
    ("epoc", "hospitalizado"),
    ("cardiovascular", "hospitalizado"),
    ("sexo_hombre", "hospitalizado"),
    ("sexo_hombre", "defuncion"),
]

t1 = time.perf_counter()
exprs = [F.corr(a, b).alias(f"{a}__vs__{b}") for a, b in pares]
fila_corr = df.agg(*exprs).collect()[0]
t_pares = round(time.perf_counter() - t1, 3)
tiempos.append(("correlaciones_pearson_pares_sql", total_filas, t_pares))
print(f"[2/3] Correlaciones por pares (17 pares) calculadas en Spark en {t_pares} s")

filas_pares = []
for a, b in pares:
    val = fila_corr[f"{a}__vs__{b}"]
    r = round(float(val), 4) if val is not None else 0.0
    abs_r = abs(r)
    intensidad = (
        "Fuerte" if abs_r >= 0.5 else
        "Moderada" if abs_r >= 0.3 else
        "Debil" if abs_r >= 0.1 else
        "Muy debil"
    )
    filas_pares.append((a, b, r, abs_r, intensidad))

filas_pares.sort(key=lambda x: x[3], reverse=True)

print("\n--- TOP CORRELACIONES DE PEARSON (SPARK) ---")
print(f"{'Variable A':<16} {'Variable B':<16} {'Pearson r':>10}  {'Fuerza'}")
for a, b, r, _, fuerza in filas_pares:
    print(f"{a:<16} {b:<16} {r:>10.4f}  {fuerza}")

# 3. Matriz completa 14x14 con Spark MLlib Correlation
cols_matriz = [
    "edad", "sexo_hombre", "hospitalizado", "defuncion", "neumonia",
    "diabetes", "obesidad", "hipertension", "epoc", "asma",
    "inmusupr", "cardiovascular", "renal_cronica", "tabaquismo"
]
t2 = time.perf_counter()
df_mat = df.select(*cols_matriz).na.drop()
n_mat = df_mat.count()
vec_df = VectorAssembler(inputCols=cols_matriz, outputCol="features").transform(df_mat).select("features")
mat = Correlation.corr(vec_df, "features", "pearson").head()[0].toArray()
t_matriz = round(time.perf_counter() - t2, 3)
tiempos.append(("matriz_correlacion_mllib_14x14", n_mat, t_matriz))
print(f"\n[3/3] Matriz 14x14 MLlib ({n_mat:,} filas completas) en {t_matriz} s")

# Guardar CSVs locales
p_pares = RES / "correlaciones_pares.csv"
p_mat_ancho = RES / "matriz_correlacion.csv"
p_mat_largo = RES / "matriz_correlacion_larga.csv"
p_tiempos = RES / "tiempos_correlacion.csv"

with open(p_pares, "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(["variable_a", "variable_b", "pearson_r", "abs_r", "intensidad"])
    w.writerows(filas_pares)

with open(p_mat_ancho, "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(["variable"] + cols_matriz)
    for i, c in enumerate(cols_matriz):
        w.writerow([c] + [round(float(mat[i][j]), 4) for j in range(len(cols_matriz))])

with open(p_mat_largo, "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(["variable_x", "variable_y", "pearson_r"])
    for i in range(len(cols_matriz)):
        for j in range(len(cols_matriz)):
            w.writerow([cols_matriz[i], cols_matriz[j], round(float(mat[i][j]), 4)])

with open(p_tiempos, "w", newline="", encoding="utf-8") as f:
    w = csv.writer(f)
    w.writerow(["etapa", "registros_procesados", "tiempo_segundos"])
    w.writerows(tiempos)

# Subir CSVs a PostgreSQL via Spark JDBC (100% JVM, evita bug de Python 3.14)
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

subir_csv_jdbc(p_pares, "p5_ml.correlaciones_pares")
subir_csv_jdbc(p_mat_largo, "p5_ml.matriz_correlacion")
subir_csv_jdbc(p_tiempos, "p5_ml.tiempos_spark")

# Generar prompt para interpretacion semiautomatica con LLM
tabla_md = "\n".join([f"| {a} | {b} | {r:.4f} | {fuerza} |" for a, b, r, _, fuerza in filas_pares])
prompt_llm = f"""Actua como epidemiólogo y científico de datos. Analiza las siguientes correlaciones de Pearson calculadas en Apache Spark 3.5 sobre {total_filas:,} registros de vigilancia COVID-19 en México (2022-2023), donde {resumen['hosp']:,} ({pct_hosp:.2f}%) fueron hospitalizados y {resumen['defs']:,} ({pct_def:.2f}%) fallecieron.

| Variable A | Variable B | Pearson r | Intensidad |
|---|---|---:|---|
{tabla_md}

Responde de forma técnica y concisa:
1. ¿Cuáles son los 3 hallazgos clínicos más relevantes y qué explican?
2. ¿Por qué correlaciones como diabetes-defunción u obesidad-defunción salen numéricamente bajas en Pearson aunque sean factores de riesgo conocidos (efecto de prevalencia y desbalanceo de clases)?
3. Explica brevemente por qué estas correlaciones NO implican causalidad directa.
"""
(INTERP / "prompt_llm_correlaciones.txt").write_text(prompt_llm, encoding="utf-8")

print("\nOK -> Tablas escritas en PostgreSQL: p5_ml.correlaciones_pares, p5_ml.matriz_correlacion, p5_ml.tiempos_spark")
print("OK -> Prompt LLM guardado en: interpretacion/prompt_llm_correlaciones.txt")
spark.stop()