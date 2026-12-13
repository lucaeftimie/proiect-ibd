#!/usr/bin/env bash
# ==============================================================================
# Hadoop Docker Storage & Loop Device Troubleshooting / Setup Reference
# ==============================================================================
# Covers:
#   1. Checking Arch Linux kernel vs. installed modules (modprobe loop)
#   2. Fixing Host Bind-Mount Ownership 
#   2. Resolving HDFS Incompatible clusterIDs after a NameNode format
#   4. Recreating/starting DataNode containers & verifying status
# ==============================================================================

set -euo pipefail

# --- Configuration ---
BASE_DIR="/home/luca/proiecte/proiect_ibd/docker_volumes/hadoop_storage"
COMPOSE_DIR="/home/luca/proiecte/proiect_ibd/scripts" # Update if docker-compose.yaml is in proiect_ibd

IMG1="${BASE_DIR}/datanode1.img"
IMG2="${BASE_DIR}/datanode2.img"
MNT1="${BASE_DIR}/dn1"
MNT2="${BASE_DIR}/dn2"

# Container user/group IDs (verified via: docker compose run --rm --entrypoint id datanode-a)
HADOOP_UID=1001
HADOOP_GID=100

echo "=== 1. Checking Kernel Loop Module ==="
if ! lsmod | grep -q "^loop"; then
    if ! sudo modprobe loop 2>/dev/null; then
        echo "ERROR: Cannot load 'loop' module. Running kernel ($(uname -r)) does not match /lib/modules."
        echo "Installed modules: $(ls /lib/modules)"
        echo "FIX: Reboot your machine to load the updated kernel, then re-run this script."
        exit 1
    fi
fi
echo "Loop module is active."

echo "Verified active mounts:"
lsblk -f | grep loop

echo "=== 2. Fixing Host Bind-Mount Ownership (${HADOOP_UID}:${HADOOP_GID}) ==="
# Must run AFTER mounting so permissions apply inside the ext4 image filesystem
sudo chown -R "${HADOOP_UID}:${HADOOP_GID}" "${MNT1}" "${MNT2}"
sudo chmod 700 "${MNT1}" "${MNT2}"

# ==============================================================================
# OPTIONAL: Reset DataNode clusterID metadata (Uncomment ONLY if NameNode was
# reformatted and DataNodes exit with 'Incompatible clusterIDs')
# ==============================================================================
 echo "=== 3. Clearing stale DataNode clusterID metadata ==="
 sudo rm -rf "${MNT1}/current" "${MNT2}/current"

echo "=== 4. Recreating & Starting DataNodes ==="
# --force-recreate ensures any volume path updates in docker-compose.yaml are applied
docker compose up -d --force-recreate datanode-a datanode-b

echo "Waiting 10 seconds to verify DataNodes stay running..."
sleep 10
docker compose ps

echo "=== Quick Reference Diagnostics ==="
echo "  Check logs:        docker compose logs --tail=40 datanode-a datanode-b"
echo "  Check mounts:      findmnt ${MNT1} ${MNT2}"
echo "  Test write access: docker compose run --rm --entrypoint bash datanode-a -c 'id && ls -ld /tmp/hadoop-hadoop/dfs/data'"
echo "  HDFS NameNode UI:  http://localhost:9870"
echo "  YARN Resource UI:  http://localhost:8088"
