import os, time
from pyspark.sql import SparkSession

t0 = time.perf_counter()
spark = (
    SparkSession.builder
    .master("local[*]")
    .appName("P5_Test_JDBC")
    .config("spark.jars.packages", "org.postgresql:postgresql:42.7.4")
    .config("spark.driver.memory", "4g")
    .getOrCreate()
)
spark.sparkContext.setLogLevel("ERROR")

df = (
    spark.read.format("jdbc")
    .option("url", "jdbc:postgresql://localhost:5432/covid20a23sedi")
    .option("dbtable", "p5_ml.vw_dataset_ml")
    .option("user", "postgres")
    .option("password", os.environ["PGPASSWORD"])
    .option("driver", "org.postgresql.Driver")
    .option("partitionColumn", "entidad_res")
    .option("lowerBound", "1")
    .option("upperBound", "32")
    .option("numPartitions", "8")
    .load()
)

total = df.count()
print(f"Conexion Spark-PostgreSQL OK | Filas leidas: {total:,} | Tiempo: {time.perf_counter() - t0:.2f} s")
spark.stop()