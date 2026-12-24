# Spruce Evaluation

This repository contains the artifact for evaluating Spruce. The evaluations should be run using Docker.

## Prerequisite

In order for Docker to have access to an NVIDIA GPU, it requires NVIDIA Container Toolkit.
Please refer to the official [installation guide](https://docs.nvidia.com/datacenter/cloud-native/container-toolkit/latest/install-guide.html) provided
by NVIDIA.
If everything is installed correctly, this command should successfully run `nvidia-smi` on a Docker container.

```sh
docker run --rm --runtime=nvidia --gpus all nvidia/cuda:13.5.0-base-ubuntu26.04 nvidia-smi
```

## Clone the Repository

```sh
git clone github.com/secona/spruce-eval
cd spruce-eval
git submodule update --depth=1 --recursive --init
```

Make sure to also update the submodules as the Dockerfile requires it.

## Setup Docker Image

```sh
docker build -t spruce-eval .
```

## Run the Evaluations in Docker

```sh
docker run -it --rm --gpus all --cap-add=SYS_ADMIN -v "$PWD:/work" spruce-eval uv run bash run_all.sh
ls results
```

The results of the evaluation is in the `results` directory.
