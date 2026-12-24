FROM ghcr.io/secona/spruce:latest AS spruce

ARG CUDA_ARCH=86

# ==============================================================================
# Builder
# ==============================================================================

FROM nvidia/cuda:13.2.0-devel-ubuntu24.04@sha256:f9492f2eea77fbc3d0c14fa8738f35946b42da72917bf5959d284ca39b4f209a AS builder

COPY --from=spruce /opt/llvm /opt/llvm

RUN cmake \
        -S /src/spruce \
        -B /build \
        -G Ninja \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_PREFIX_PATH=/opt/llvm \
        -DCMAKE_CUDA_ARCHITECTURES="${CUDA_ARCH}" \
    && cmake --build /build --parallel "$(nproc)"

# ==============================================================================
# Runtime
# ==============================================================================

FROM spruce

COPY --from=spruce /opt/llvm /opt/llvm
COPY --from=spruce /opt/spruce /opt/spruce

# Install UV.
COPY --from=ghcr.io/astral-sh/uv:latest /uv /uvx /bin/
RUN uv python pin 3.12

# Install NSight Compute.
RUN apt-get update \
    && apt-get install -y --no-install-recommends cuda-nsight-compute-13-2 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /work
