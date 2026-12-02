#!/usr/bin/env bash

set -euxo pipefail

# Create the GraphDB user (skip if a provisioner retry already created it)
id -u graphdb &>/dev/null || useradd --comment "GraphDB Service User" --create-home --system --shell /bin/bash --user-group graphdb

# Create GraphDB directories
mkdir -p /etc/graphdb \
         /etc/graphdb-cluster-proxy \
         /var/opt/graphdb/node \
         /var/opt/graphdb/cluster-proxy

# Download and install GraphDB (skip if a provisioner retry already installed it,
# since the source dist dir is consumed by the mv below and can't be moved twice)
#
# Download and unzip in /var/tmp on the root disk. On Ubuntu 26.04 /tmp is tmpfs
# in RAM, and the default t3.small/t4g.small build instances have 2 GB, too little
# for the dist zip plus its extracted tree.
# Staging on the same filesystem as /opt also makes the final mv an atomic rename,
# so a failed unzip never leaves a half-populated /opt/graphdb-<version> behind.
if [[ ! -d /opt/graphdb-${GRAPHDB_VERSION} ]]; then
  GRAPHDB_STAGING_DIR=/var/tmp/graphdb-install
  rm -rf "${GRAPHDB_STAGING_DIR}"
  mkdir -p "${GRAPHDB_STAGING_DIR}"
  cd "${GRAPHDB_STAGING_DIR}"

  curl -fsSL -O https://maven.ontotext.com/repository/owlim-releases/com/ontotext/graphdb/graphdb/"${GRAPHDB_VERSION}"/graphdb-"${GRAPHDB_VERSION}"-dist.zip

  unzip -q graphdb-"${GRAPHDB_VERSION}"-dist.zip
  rm graphdb-"${GRAPHDB_VERSION}"-dist.zip
  mv graphdb-"${GRAPHDB_VERSION}" /opt/graphdb-"${GRAPHDB_VERSION}"

  cd /
  rm -rf "${GRAPHDB_STAGING_DIR}"
fi
ln -sfn /opt/graphdb-"${GRAPHDB_VERSION}" /opt/graphdb

cp /var/tmp/graphdb.env /etc/graphdb/graphdb.env
cp /var/tmp/graphdb-cluster-proxy.env /etc/graphdb/graphdb-cluster-proxy.env

chown -R graphdb:graphdb /etc/graphdb \
                         /etc/graphdb-cluster-proxy \
                         /opt/graphdb \
                         /opt/graphdb-${GRAPHDB_VERSION} \
                         /var/opt/graphdb

# Configure systemd for GraphDB and GraphDB proxy
cp /var/tmp/graphdb-cluster-proxy.service /lib/systemd/system/graphdb-cluster-proxy.service
cp /var/tmp/graphdb.service /lib/systemd/system/graphdb.service

systemctl daemon-reload
systemctl enable graphdb.service
systemctl start graphdb.service

# Clean up the config/unit files staged in /var/tmp by the packer file provisioner.
# Safe ONLY because this is the last line of the last provisioner script: if a
# later step fails, the shell provisioner retries the whole chain from
# 1-setup.sh, and 1-setup.sh/3-install-graphdb.sh's cp's need these files still
# in /var/tmp to be retry-safe. If you add steps after this block (here or in a new
# script appended to build.pkr.hcl's scripts list), move this cleanup to run
# after them instead, or the next retry will fail on a missing cp source again.
rm -f /var/tmp/prometheus.yaml /var/tmp/cloudwatch-agent-config.json \
      /var/tmp/graphdb.env /var/tmp/graphdb-cluster-proxy.env \
      /var/tmp/graphdb.service /var/tmp/graphdb-cluster-proxy.service
