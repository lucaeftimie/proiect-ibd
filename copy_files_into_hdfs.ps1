docker compose exec namenode hdfs dfs -mkdir -p /data/taxi
docker compose exec namenode hdfs dfs -put /staging/yellow_tripdata_2015-01.csv /data/taxi
