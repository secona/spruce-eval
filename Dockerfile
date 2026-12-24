# TACO compiles CUDA kernels with nvcc at runtime.
FROM nvidia/cuda:13.5.0-devel-ubuntu26.04@sha256:cafb2ca8fcffb6669cd80b929830de884bd12bb6eb364b474e8fe99108249d1e

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        cmake \
        cuda-nsight-compute-13-5 \
        git \
        ninja-build \
        python3 \
    && rm -rf /var/lib/apt/lists/*

COPY --from=ghcr.io/secona/spruce:latest /opt/llvm /opt/llvm
COPY --from=ghcr.io/secona/spruce:latest /opt/spruce /opt/spruce
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/

ENV PATH="/opt/spruce/bin:/opt/llvm/bin:${PATH}"
ENV LD_LIBRARY_PATH="/opt/llvm/lib:/opt/spruce/lib:${LD_LIBRARY_PATH}"
ENV CMAKE_PREFIX_PATH="/opt/llvm:/opt/spruce"

WORKDIR /work
RUN uv python pin 3.12

ARG CUDA_ARCH=86
ARG BUILD_JOBS

RUN --mount=type=bind,target=/work,rw \
    cmake -S . -B /tmp/spruce-eval-build -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_CUDA_ARCHITECTURES="${CUDA_ARCH}" \
    && cmake --build /tmp/spruce-eval-build --parallel "${BUILD_JOBS:-$(nproc)}" \
    && mkdir -p /opt/spruce/bin \
    && cp -a /tmp/spruce-eval-build/bin/. /opt/spruce/bin/ \
    && rm -rf /tmp/spruce-eval-build
