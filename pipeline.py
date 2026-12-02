from pyspark.sql import SparkSession
from pyspark.sql.functions import col, round as spark_round, count, sum as spark_sum, avg

spark = (
    SparkSession.builder
    .appName("UniversityDatasetPipeline")
    .getOrCreate()
)

# 1. Read raw CSV from HDFS with automatic schema inference
raw_df = (
    spark.read
    .option("header", "true")
    .option("inferSchema", "true")
    .csv("hdfs://namenode:8020/datasets/raw/trips.csv")
)

# 2. Data Cleaning & Feature Engineering
clean_df = (
    raw_df
    .filter((col("fare_amount") > 0) & (col("distance_km") > 0))
    .withColumn("cost_per_km", spark_round(col("fare_amount") / col("distance_km"), 2))
)

# 3. Distributed Aggregation
summary_df = (
    clean_df
    .groupBy("city", "payment_type")
    .agg(
        count("trip_id").alias("total_trips"),
        spark_round(spark_sum("fare_amount"), 2).alias("total_revenue"),
        spark_round(avg("cost_per_km"), 2).alias("avg_cost_per_km"),
    )
    .orderBy(col("total_revenue").desc())
)

print("=== CLEANED RECORDS ===")
clean_df.show()

print("=== CITY & PAYMENT SUMMARY ===")
summary_df.show()

# 4. Write analytical outputs back to HDFS in Parquet format
clean_df.write.mode("overwrite").parquet("hdfs://namenode:8020/datasets/processed/clean_trips")
summary_df.write.mode("overwrite").parquet("hdfs://namenode:8020/datasets/processed/city_summary")

spark.stop()
