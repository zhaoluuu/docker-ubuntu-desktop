#!/bin/sh
set -eu

INSTALL_PYTORCH=${INSTALL_PYTORCH:-1}
INSTALL_TENSORFLOW=${INSTALL_TENSORFLOW:-1}
INSTALL_HUGGINGFACE=${INSTALL_HUGGINGFACE:-1}
INSTALL_JUPYTERLAB=${INSTALL_JUPYTERLAB:-1}
INSTALL_PADDLE=${INSTALL_PADDLE:-1}
INSTALL_VIS_TOOLS=${INSTALL_VIS_TOOLS:-1}

AI_PIP_INDEX_URL=${AI_PIP_INDEX_URL:-https://pypi.tuna.tsinghua.edu.cn/simple}
AI_PIP_TRUSTED_HOST=${AI_PIP_TRUSTED_HOST:-pypi.tuna.tsinghua.edu.cn}
PYTORCH_PACKAGES=${PYTORCH_PACKAGES:-torch torchvision torchaudio}
PYTORCH_EXTRA_INDEX_URL=${PYTORCH_EXTRA_INDEX_URL:-}
TENSORFLOW_PACKAGE=${TENSORFLOW_PACKAGE:-tensorflow}
PADDLE_PACKAGE=${PADDLE_PACKAGE:-paddlepaddle}
HUGGINGFACE_PACKAGES=${HUGGINGFACE_PACKAGES:-huggingface_hub transformers datasets accelerate peft evaluate safetensors sentencepiece diffusers gradio}
JUPYTER_PACKAGES=${JUPYTER_PACKAGES:-jupyterlab notebook ipywidgets ipykernel}
VIS_PACKAGES=${VIS_PACKAGES:-tensorboard wandb}
COMMON_DATA_PACKAGES=${COMMON_DATA_PACKAGES:-numpy pandas scipy scikit-learn matplotlib seaborn plotly pillow opencv-python}

pip_install() {
    python3 -m pip install --no-cache-dir \
        -i "${AI_PIP_INDEX_URL}" \
        --trusted-host "${AI_PIP_TRUSTED_HOST}" \
        "$@"
}

install_pip_packages() {
    pip_install "$@"
}

apt-get update
apt-get install -y --no-install-recommends \
    python3-dev \
    python3-venv \
    pkg-config \
    cmake

pip_install --upgrade pip setuptools wheel

install_pip_packages ${COMMON_DATA_PACKAGES}

if [ "${INSTALL_JUPYTERLAB}" = "1" ]; then
    install_pip_packages ${JUPYTER_PACKAGES}
fi

if [ "${INSTALL_VIS_TOOLS}" = "1" ]; then
    install_pip_packages ${VIS_PACKAGES}
fi

if [ "${INSTALL_HUGGINGFACE}" = "1" ]; then
    install_pip_packages ${HUGGINGFACE_PACKAGES}
fi

if [ "${INSTALL_PYTORCH}" = "1" ]; then
    if [ -n "${PYTORCH_EXTRA_INDEX_URL}" ]; then
        python3 -m pip install --no-cache-dir \
            -i "${AI_PIP_INDEX_URL}" \
            --trusted-host "${AI_PIP_TRUSTED_HOST}" \
            --extra-index-url "${PYTORCH_EXTRA_INDEX_URL}" \
            ${PYTORCH_PACKAGES}
    else
        install_pip_packages ${PYTORCH_PACKAGES}
    fi
fi

if [ "${INSTALL_TENSORFLOW}" = "1" ]; then
    install_pip_packages "${TENSORFLOW_PACKAGE}"
fi

if [ "${INSTALL_PADDLE}" = "1" ]; then
    install_pip_packages "${PADDLE_PACKAGE}"
fi

mkdir -p /opt/ai/notebooks /opt/ai/tensorboard
