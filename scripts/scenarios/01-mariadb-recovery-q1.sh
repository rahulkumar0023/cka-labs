#!/usr/bin/env zsh

set -euo pipefail

CLUSTER_NAME="cka-practice-hub"
CONTEXT="kind-${CLUSTER_NAME}"
LAB_IMAGE="cka-practice-hub/lab-server:ssh-v2"
LAB_CONTAINER="cka-practice-hub-lab-server"
SSH_PORT="2222"
SCENARIO_NAMESPACE="mariadb"
SCENARIO_PV="mariadb-pv"
TEMP_PVC="mariadb-pvc"
SEED_POD="mariadb-seed"
PV_HOSTPATH="/mnt/cka-mariadb-pv"
PROJECT_ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
LAB_DIR="/tmp/cka-practice-hub-lab/mariadb-q1"
KUBECONFIG_FILE="${LAB_DIR}/kubeconfig"
MANIFEST_FILE="${LAB_DIR}/mariadb-deploy.yaml"
QUESTION_FILE="${LAB_DIR}/QUESTION.md"
BUILD_LOG="${LAB_DIR}/lab-server-build.log"
SOURCE_README="/Users/rahulkumar/cka/q1/README-Scenario.txt"
SOURCE_SETUP="/Users/rahulkumar/cka/q1/setup-mariadb-scenario.sh"
SOURCE_MANIFEST="/Users/rahulkumar/cka/q1/mariadb-deploy.yaml"
CLUSTER_NOTE="  - Reused the existing kind cluster"

if ! kind get clusters | grep -qx "${CLUSTER_NAME}"; then
  kind create cluster --name "${CLUSTER_NAME}" --wait 60s >/dev/null
  CLUSTER_NOTE="  - Created the kind cluster as part of provisioning"
fi

kubectl config use-context "${CONTEXT}" >/dev/null 2>&1 || true

mkdir -p "${LAB_DIR}"

for required_file in "${SOURCE_README}" "${SOURCE_SETUP}" "${SOURCE_MANIFEST}"; do
  if [[ ! -f "${required_file}" ]]; then
    echo "Scenario source file not found: ${required_file}"
    exit 1
  fi
done

kubectl create namespace "${SCENARIO_NAMESPACE}" --dry-run=client -o yaml | kubectl apply -f - >/dev/null
kubectl delete deployment mariadb -n "${SCENARIO_NAMESPACE}" --ignore-not-found=true >/dev/null 2>&1 || true
kubectl delete service mariadb -n "${SCENARIO_NAMESPACE}" --ignore-not-found=true >/dev/null 2>&1 || true
kubectl delete pod "${SEED_POD}" -n "${SCENARIO_NAMESPACE}" --ignore-not-found=true >/dev/null 2>&1 || true
kubectl delete pvc mariadb -n "${SCENARIO_NAMESPACE}" --ignore-not-found=true >/dev/null 2>&1 || true
kubectl delete pvc "${TEMP_PVC}" -n "${SCENARIO_NAMESPACE}" --ignore-not-found=true >/dev/null 2>&1 || true
kubectl delete pv "${SCENARIO_PV}" --ignore-not-found=true >/dev/null 2>&1 || true

kubectl apply -f - <<EOF >/dev/null
apiVersion: v1
kind: PersistentVolume
metadata:
  name: ${SCENARIO_PV}
spec:
  capacity:
    storage: 250Mi
  accessModes:
    - ReadWriteOnce
  storageClassName: standard
  persistentVolumeReclaimPolicy: Retain
  volumeMode: Filesystem
  hostPath:
    path: ${PV_HOSTPATH}
    type: DirectoryOrCreate
EOF

kubectl patch pv "${SCENARIO_PV}" \
  --type=json \
  -p='[{"op":"remove","path":"/spec/claimRef"}]' >/dev/null 2>&1 || true

kubectl apply -f - <<EOF >/dev/null
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: ${TEMP_PVC}
  namespace: ${SCENARIO_NAMESPACE}
spec:
  accessModes:
    - ReadWriteOnce
  storageClassName: standard
  volumeName: ${SCENARIO_PV}
  resources:
    requests:
      storage: 250Mi
EOF

kubectl -n "${SCENARIO_NAMESPACE}" wait \
  --for=jsonpath='{.status.phase}'=Bound \
  "pvc/${TEMP_PVC}" \
  --timeout=60s >/dev/null

kubectl apply -f - <<EOF >/dev/null
apiVersion: v1
kind: Pod
metadata:
  name: ${SEED_POD}
  namespace: ${SCENARIO_NAMESPACE}
spec:
  restartPolicy: Never
  containers:
    - name: seed
      image: busybox:1.36
      command:
        - sh
        - -lc
        - |
          echo "do-not-delete: retained PV data" > /data/PREEXISTING_DATA.txt
      volumeMounts:
        - name: data
          mountPath: /data
  volumes:
    - name: data
      persistentVolumeClaim:
        claimName: ${TEMP_PVC}
EOF

kubectl -n "${SCENARIO_NAMESPACE}" wait \
  --for=jsonpath='{.status.phase}'=Succeeded \
  "pod/${SEED_POD}" \
  --timeout=60s >/dev/null

kubectl delete pod "${SEED_POD}" -n "${SCENARIO_NAMESPACE}" --ignore-not-found=true >/dev/null 2>&1 || true
kubectl delete pvc "${TEMP_PVC}" -n "${SCENARIO_NAMESPACE}" --ignore-not-found=true >/dev/null 2>&1 || true

# The provided setup script leaves the PV Released. Clear the stale claimRef so the
# candidate can rebind it by creating the new PVC described in the prompt.
kubectl patch pv "${SCENARIO_PV}" \
  --type=json \
  -p='[{"op":"remove","path":"/spec/claimRef"}]' >/dev/null 2>&1 || true

kubectl wait --for=jsonpath='{.status.phase}'=Available "pv/${SCENARIO_PV}" --timeout=60s >/dev/null 2>&1 || true

awk '
  $0 == "cat <<EOF | kubectl apply -f -" { in_manifest=1; next }
  in_manifest && $0 == "EOF" { exit }
  in_manifest || /^#/ { print }
' "${SOURCE_MANIFEST}" > "${MANIFEST_FILE}"

if [[ ! -s "${MANIFEST_FILE}" ]]; then
  echo "Failed to extract the deployment manifest from ${SOURCE_MANIFEST}."
  exit 1
fi

cat > "${QUESTION_FILE}" <<'EOF'
# CKA Scenario: MariaDB Deployment deleted, PV retained for reuse

The lab is already prepared for you.

- One PersistentVolume exists and is retained for reuse
- The MariaDB Deployment was deleted from the `mariadb` namespace
- Only one PV exists in the cluster for this exercise

## Your task

1. Create a PersistentVolumeClaim named `mariadb` in the `mariadb` namespace.
2. The PVC spec must use:
   - `accessModes: ReadWriteOnce`
   - `storage: 250Mi`
3. Edit `~/mariadb-deploy.yaml` so it uses the PVC you created.
4. Apply the updated manifest.
5. Verify the MariaDB Deployment becomes ready and stable.

## Useful checks

- `kubectl get pv`
- `kubectl get pvc -n mariadb`
- `kubectl get deploy,pods -n mariadb`
EOF

chmod 644 "${QUESTION_FILE}"
chmod 666 "${MANIFEST_FILE}"

kind get kubeconfig --name "${CLUSTER_NAME}" > "${KUBECONFIG_FILE}"
sed -i.bak \
  -e "s#server: https://127\\.0\\.0\\.1:[0-9][0-9]*#server: https://${CLUSTER_NAME}-control-plane:6443#g" \
  -e "s#server: https://0\\.0\\.0\\.0:[0-9][0-9]*#server: https://${CLUSTER_NAME}-control-plane:6443#g" \
  "${KUBECONFIG_FILE}"
rm -f "${KUBECONFIG_FILE}.bak"
chmod 644 "${KUBECONFIG_FILE}"

if ! docker image inspect "${LAB_IMAGE}" >/dev/null 2>&1; then
  if ! docker build -t "${LAB_IMAGE}" -f "${PROJECT_ROOT}/docker/lab-server/Dockerfile" "${PROJECT_ROOT}" >"${BUILD_LOG}" 2>&1; then
    cat "${BUILD_LOG}"
    exit 1
  fi
fi

docker rm -f "${LAB_CONTAINER}" >/dev/null 2>&1 || true
docker run -d \
  --name "${LAB_CONTAINER}" \
  --network kind \
  -p "${SSH_PORT}:22" \
  -v "${LAB_DIR}:/home/candidate/lab" \
  "${LAB_IMAGE}" >/dev/null

ssh_ready=0
for _ in {1..30}; do
  if nc -z 127.0.0.1 "${SSH_PORT}" >/dev/null 2>&1; then
    ssh_ready=1
    break
  fi
  sleep 1
done

if [[ "${ssh_ready}" -ne 1 ]]; then
  echo "Lab server container started, but SSH did not become ready on port ${SSH_PORT} within 30 seconds."
  exit 1
fi

echo "Lab ready.

SSH access:
  ssh candidate@localhost -p ${SSH_PORT}

Password:
  cka

Prepared files on the lab server:
  ~/QUESTION.md
  ~/mariadb-deploy.yaml

Environment:
${CLUSTER_NOTE}
  - kubectl is preconfigured for ${CONTEXT} after you SSH in
  - Scenario source files were loaded from /Users/rahulkumar/cka/q1
  - A retained PV named mariadb-pv already exists
  - The retained PV points at ${PV_HOSTPATH} inside the cluster node
  - The mariadb deployment is deleted, so you must recreate it
  - This single SSH lab server is reused for each scenario

When you finish:
  kubectl get pvc -n mariadb
  kubectl get pv
  kubectl get deployment,pods -n mariadb"
