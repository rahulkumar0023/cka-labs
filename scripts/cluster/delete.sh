#!/usr/bin/env zsh

set -euo pipefail

CLUSTER_NAME="cka-practice-hub"
LAB_CONTAINER="cka-practice-hub-mariadb-q1"

docker rm -f "${LAB_CONTAINER}" >/dev/null 2>&1 || true
docker rm -f cka-practice-hub-lab-server >/dev/null 2>&1 || true
docker rm -f cka-practice-hub-workspace >/dev/null 2>&1 || true

if ! kind get clusters | grep -qx "${CLUSTER_NAME}"; then
  echo "Cluster '${CLUSTER_NAME}' does not exist."
  exit 0
fi

kind delete cluster --name "${CLUSTER_NAME}"

echo "Cluster '${CLUSTER_NAME}' was deleted."
