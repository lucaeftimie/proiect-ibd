docker compose run --rm -u root namenode chown -R hadoop:users /tmp/hadoop-hadoop
docker compose run --rm -u root datanode_a chown -R hadoop:users /tmp/hadoop-hadoop
docker compose run --rm -u root datanode_b chown -R hadoop:users /tmp/hadoop-hadoop
