#!/bin/bash

# usage: ./docker_build.sh 20.04-cu11.0.3

# echo "argv: $1"
UBUNTU_VERSION=`echo $1 | awk -F '-cu' '{print $1}'`
CUDA_VERSION=`echo $1 | awk -F '-cu' '{print $2}'`
echo "ubuntu version:${UBUNTU_VERSION},cuda version:${CUDA_VERSION}"

# check ubuntu version
if [[(${UBUNTU_VERSION} != "18.04") && (${UBUNTU_VERSION} != "20.04") && (${UBUNTU_VERSION} != "22.04") && (${UBUNTU_VERSION} != "24.04")]];then
    echo "Invalid ubuntu version:${UBUNTU_VERSION}"
    exit -1
fi

# pull base image (ubuntu/cuda)
if [[("${CUDA_VERSION}" == "")]];then
    BASE_IMAGE=ubuntu:${UBUNTU_VERSION}
else
    BASE_IMAGE=nvidia/cuda:${CUDA_VERSION}-devel-ubuntu${UBUNTU_VERSION}
fi
echo ${BASE_IMAGE}

if docker image inspect ${BASE_IMAGE} >/dev/null 2>&1; then
    echo "Base image already exists locally, skip pull: ${BASE_IMAGE}"
else
    docker pull ${BASE_IMAGE}
    if [[ $? != 0 ]]; then 
        echo "Failed to pull docker image '${BASE_IMAGE}'"
        exit -2
    fi
fi

# build ubuntu-desktop image
if [[("${CUDA_VERSION}" == "")]];then
    DOCKER_TAG=${UBUNTU_VERSION}
else
    DOCKER_TAG=${UBUNTU_VERSION}-cu${CUDA_VERSION}
fi

BUILD_ARGS=()
for build_arg in \
    INSTALL_AI_STACK \
    INSTALL_PYTORCH \
    INSTALL_TENSORFLOW \
    INSTALL_HUGGINGFACE \
    INSTALL_JUPYTERLAB \
    INSTALL_PADDLE \
    INSTALL_VIS_TOOLS \
    AI_PIP_INDEX_URL \
    AI_PIP_TRUSTED_HOST \
    PYTORCH_PACKAGES \
    PYTORCH_EXTRA_INDEX_URL \
    TENSORFLOW_PACKAGE \
    PADDLE_PACKAGE \
    HUGGINGFACE_PACKAGES \
    JUPYTER_PACKAGES \
    VIS_PACKAGES \
    COMMON_DATA_PACKAGES
do
    if [[ -n "${!build_arg}" ]]; then
        BUILD_ARGS+=(--build-arg "${build_arg}=${!build_arg}")
    fi
done

docker build ubuntu-desktop --file ubuntu-desktop/${UBUNTU_VERSION}/Dockerfile \
             --build-arg BASE_IMAGE=${BASE_IMAGE} \
             "${BUILD_ARGS[@]}" \
             --tag ubuntu-desktop:${DOCKER_TAG}
if [[ $? != 0 ]]; then 
    echo "Failed to build docker image 'ubuntu-desktop:${DOCKER_TAG}'"
    exit -3
fi

exit 0
