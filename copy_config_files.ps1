docker compose cp namenode:/opt/hadoop/etc/hadoop/core-site.xml docker_volumes/spark/config/
docker compose cp namenode:/opt/hadoop/etc/hadoop/hdfs-site.xml docker_volumes/spark/config/
docker compose cp resourcemanager:/opt/hadoop/etc/hadoop/yarn-site.xml docker_volumes/spark/config/

docker compose restart spark

docker compose exec spark ls -lh /opt/hadoop/etc/hadoop/

