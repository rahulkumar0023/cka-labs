#!/usr/bin/env bash

set -euo pipefail

export DISPLAY=:1
export HOME=/home/candidate
export USER=candidate
export XDG_RUNTIME_DIR=/tmp/candidate-runtime
LAB_HOME=/home/candidate/lab

mkdir -p "${LAB_HOME}" "${HOME}/.kube" "${HOME}/Desktop" "${XDG_RUNTIME_DIR}"
mkdir -p "${HOME}/.vscodium-data"
touch /tmp/xvfb.log /tmp/openbox.log /tmp/tint2.log /tmp/x11vnc.log /tmp/novnc.log /tmp/firefox.log /tmp/codium.log /tmp/xterm.log /tmp/layout.log

if [ -f "${LAB_HOME}/mariadb-deploy.yaml" ]; then
  ln -snf "${LAB_HOME}/mariadb-deploy.yaml" "${HOME}/mariadb-deploy.yaml"
fi

if [ -f "${LAB_HOME}/QUESTION.md" ]; then
  ln -snf "${LAB_HOME}/QUESTION.md" "${HOME}/QUESTION.md"
fi

chown -R candidate:candidate "${XDG_RUNTIME_DIR}" "${HOME}/Desktop" "${HOME}/.vscodium-data"

Xvfb :1 -screen 0 1680x960x24 >/tmp/xvfb.log 2>&1 &
sleep 2

su - candidate -c "env DISPLAY=:1 XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR} openbox-session" >/tmp/openbox.log 2>&1 &
sleep 1
su - candidate -c "env DISPLAY=:1 HOME=${HOME} USER=${USER} XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR} tint2" >/tmp/tint2.log 2>&1 &
sleep 1

x11vnc -display :1 -forever -shared -nopw -rfbport 5900 -listen 0.0.0.0 >/tmp/x11vnc.log 2>&1 &
/usr/share/novnc/utils/novnc_proxy --listen 6080 --vnc localhost:5900 >/tmp/novnc.log 2>&1 &

su - candidate -c "env DISPLAY=:1 HOME=${HOME} USER=${USER} XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR} codium --no-sandbox --disable-gpu --user-data-dir=${HOME}/.vscodium-data --new-window --disable-workspace-trust ${LAB_HOME}" >/tmp/codium.log 2>&1 &
sleep 2
su - candidate -c "env DISPLAY=:1 HOME=${HOME} USER=${USER} XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR} xterm -T 'Lab Terminal' -geometry 128x34+30+70 -fa Monospace -fs 11 -e /bin/bash -lc 'cd ${LAB_HOME}; exec bash'" >/tmp/xterm.log 2>&1 &
su - candidate -c "env DISPLAY=:1 HOME=${HOME} USER=${USER} XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR} firefox-esr --new-window https://kubernetes.io/docs/" >/tmp/firefox.log 2>&1 &

(
  sleep 8
  DISPLAY=:1 wmctrl -x -r vscodium.VSCodium -e 0,20,20,920,860 || true
  DISPLAY=:1 wmctrl -x -r xterm.XTerm -e 0,960,540,700,340 || true
  DISPLAY=:1 wmctrl -x -r Navigator.firefox-esr -e 0,960,20,700,500 || true
) >/tmp/layout.log 2>&1 &

tail -f /tmp/xvfb.log /tmp/openbox.log /tmp/tint2.log /tmp/x11vnc.log /tmp/novnc.log /tmp/firefox.log /tmp/codium.log /tmp/xterm.log /tmp/layout.log
