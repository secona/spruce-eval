FROM ghcr.io/secona/spruce:latest AS spruce

# ==============================================================================
# Builder
# ==============================================================================

FROM nvidia/cuda:13.5.0-devel-ubuntu26.04@sha256:cafb2ca8fcffb6669cd80b929830de884bd12bb6eb364b474e8fe99108249d1e AS builder

ARG CUDA_ARCH=86
ARG BUILD_JOBS

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        cmake \
        git \
        ninja-build \
        python3 \
    && rm -rf /var/lib/apt/lists/*

COPY --from=spruce /opt/llvm /opt/llvm

WORKDIR /work
COPY CMakeLists.txt ./
COPY third_party/ third_party/
COPY common/ common/
COPY exec/ exec/
COPY check/ check/
COPY tile_count/ tile_count/
COPY jit/ jit/

RUN cmake -S . -B /work/build -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_PREFIX_PATH=/opt/llvm \
        -DCMAKE_CUDA_ARCHITECTURES="${CUDA_ARCH}" \
    && cmake --build /work/build --parallel "${BUILD_JOBS:-$(nproc)}"

# ==============================================================================
# Runtime
# ==============================================================================

FROM nvidia/cuda:13.5.0-runtime-ubuntu26.04@sha256:c079a462f628b7e01e8efb9d4d12e5860f044ecece3397ab2dfaf4e8727de840 AS runtime

COPY --from=spruce /opt/llvm /opt/llvm
COPY --from=spruce /opt/spruce /opt/spruce
COPY --from=builder /work/build/bin/ /opt/spruce/bin/

ENV PATH="/opt/llvm/bin:${PATH}"
ENV LD_LIBRARY_PATH="/opt/llvm/lib:/opt/spruce/lib:${LD_LIBRARY_PATH}"
ENV CMAKE_PREFIX_PATH="/opt/llvm:/opt/spruce"

WORKDIR /work

# Install UV.
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/
RUN uv python pin 3.12

# Install Nsight Compute.
RUN apt-get update \
    && apt-get install -y --no-install-recommends libstdc++6 cuda-nsight-compute-13-5 \
    && rm -rf /var/lib/apt/lists/*
