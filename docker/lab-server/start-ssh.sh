#!/usr/bin/env bash

set -euo pipefail

export HOME=/home/candidate
LAB_HOME=/home/candidate/lab

mkdir -p "${LAB_HOME}" "${HOME}/.kube" /var/run/sshd

if [ -f "${LAB_HOME}/kubeconfig" ]; then
  ln -snf "${LAB_HOME}/kubeconfig" "${HOME}/.kube/config"
fi

if [ -f "${LAB_HOME}/mariadb-deploy.yaml" ]; then
  ln -snf "${LAB_HOME}/mariadb-deploy.yaml" "${HOME}/mariadb-deploy.yaml"
fi

if [ -f "${LAB_HOME}/QUESTION.md" ]; then
  ln -snf "${LAB_HOME}/QUESTION.md" "${HOME}/QUESTION.md"
fi

chown -R candidate:candidate "${HOME}"

ssh-keygen -A >/dev/null 2>&1

exec /usr/sbin/sshd -D -e
