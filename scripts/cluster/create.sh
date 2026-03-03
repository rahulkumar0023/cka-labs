#!/usr/bin/env zsh

set -euo pipefail

CLUSTER_NAME="cka-practice-hub"
CONTEXT="kind-${CLUSTER_NAME}"

if kind get clusters | grep -qx "${CLUSTER_NAME}"; then
  kubectl config use-context "${CONTEXT}" >/dev/null 2>&1 || true
  echo "Cluster '${CLUSTER_NAME}' already exists. Context set to ${CONTEXT}."
  exit 0
fi

kind create cluster --name "${CLUSTER_NAME}" --wait 60s
kubectl config use-context "${CONTEXT}" >/dev/null 2>&1

echo "Cluster '${CLUSTER_NAME}' created successfully."
