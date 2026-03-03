#!/usr/bin/env zsh

set -euo pipefail

CLUSTER_NAME="cka-practice-hub"
CONTEXT="kind-${CLUSTER_NAME}"

if ! kind get clusters | grep -qx "${CLUSTER_NAME}"; then
  echo "Cluster '${CLUSTER_NAME}' was not found. Creating it first."
  kind create cluster --name "${CLUSTER_NAME}" --wait 60s
fi

kubectl config use-context "${CONTEXT}" >/dev/null 2>&1 || true

kubectl delete namespace \
  mariadb \
  cka-basics \
  cka-app \
  cka-scheduling \
  cka-storage \
  cka-networking \
  cka-rbac \
  --ignore-not-found=true \
  --wait=false >/dev/null 2>&1 || true

kubectl delete pv cka-storage-pv --ignore-not-found=true >/dev/null 2>&1 || true
kubectl delete pv mariadb-retained-pv --ignore-not-found=true >/dev/null 2>&1 || true
kubectl delete pv mariadb-pv --ignore-not-found=true >/dev/null 2>&1 || true
kubectl delete clusterrole cka-pod-reader --ignore-not-found=true >/dev/null 2>&1 || true
kubectl delete clusterrolebinding cka-pod-reader-binding --ignore-not-found=true >/dev/null 2>&1 || true
docker rm -f cka-practice-hub-mariadb-q1 >/dev/null 2>&1 || true
docker rm -f cka-practice-hub-lab-server >/dev/null 2>&1 || true
docker rm -f cka-practice-hub-workspace >/dev/null 2>&1 || true

echo "Scenario namespaces, persistent volumes, and lab containers were removed. The cluster is ready for a fresh attempt."
