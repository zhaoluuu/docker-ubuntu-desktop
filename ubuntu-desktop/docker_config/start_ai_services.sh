#!/bin/sh
set -eu

USER_NAME=${USER:-ubuntu}
ENABLE_JUPYTERLAB=${ENABLE_JUPYTERLAB:-0}
ENABLE_TENSORBOARD=${ENABLE_TENSORBOARD:-0}
JUPYTER_PORT=${JUPYTER_PORT:-8888}
JUPYTER_DIR=${JUPYTER_DIR:-/opt/ai/notebooks}
JUPYTER_TOKEN=${JUPYTER_TOKEN:-ubuntu}
TENSORBOARD_PORT=${TENSORBOARD_PORT:-6006}
TENSORBOARD_LOGDIR=${TENSORBOARD_LOGDIR:-/opt/ai/tensorboard}

start_user_command() {
    su "${USER_NAME}" -c "$1"
}

if [ "${ENABLE_JUPYTERLAB}" = "1" ]; then
    mkdir -p "${JUPYTER_DIR}"
    chown -R "${USER_NAME}:${USER_NAME}" "${JUPYTER_DIR}"
    start_user_command "jupyter lab --ip=0.0.0.0 --port=${JUPYTER_PORT} --no-browser --ServerApp.root_dir='${JUPYTER_DIR}' --ServerApp.token='${JUPYTER_TOKEN}' --ServerApp.allow_origin='*' >/tmp/jupyterlab.log 2>&1 &"
fi

if [ "${ENABLE_TENSORBOARD}" = "1" ]; then
    mkdir -p "${TENSORBOARD_LOGDIR}"
    chown -R "${USER_NAME}:${USER_NAME}" "${TENSORBOARD_LOGDIR}"
    start_user_command "tensorboard --logdir='${TENSORBOARD_LOGDIR}' --host=0.0.0.0 --port=${TENSORBOARD_PORT} >/tmp/tensorboard.log 2>&1 &"
fi
