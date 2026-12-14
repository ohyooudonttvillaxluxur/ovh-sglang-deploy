# syntax=docker/dockerfile:1
ARG SGLANG_IMAGE=lmsysorg/sglang:v1.0.0@sha256:02dea624d027bf1ecd8bbab4638b7c8481f8bb90a882c5b187e609c6b7110c97
ARG CUDA_IMAGE=nvidia/cuda:13.0.3-devel-ubuntu24.04
ARG LLAMA_COMMIT=d6d4bb970bfc78caa05259f73641d686e9ab1afc
FROM ${CUDA_IMAGE} AS llama-build
ARG LLAMA_COMMIT
RUN apt-get update && apt-get install -y --no-install-recommends build-essential cmake git ca-certificates libcurl4-openssl-dev && rm -rf /var/lib/apt/lists/*
RUN git init /src/llama.cpp && cd /src/llama.cpp && git remote add origin https://github.com/ggml-org/llama.cpp.git && git fetch --depth 1 origin ${LLAMA_COMMIT} && git checkout --detach FETCH_HEAD && cmake -S . -B build -G "Unix Makefiles" -DGGML_CUDA=ON -DCMAKE_CUDA_ARCHITECTURES=90 -DGGML_NATIVE=OFF -DLLAMA_BUILD_SERVER=ON -DLLAMA_BUILD_TESTS=OFF -DLLAMA_BUILD_EXAMPLES=OFF -DLLAMA_BUILD_TOOLS=ON && cmake --build build --target llama-server -j"$(nproc)"
FROM ${SGLANG_IMAGE}
USER root
ENV XDG_CACHE_HOME=/tmp/sglang-cache MODEL_ROOT=/models MODEL_OUTPUT_PATH=/outputs
COPY --from=llama-build /src/llama.cpp/build/bin/llama-server /usr/local/bin/llama-server
COPY start.sh /usr/local/bin/start.sh
COPY supervisor.py /usr/local/bin/supervisor.py
COPY stage_models.py /usr/local/bin/stage-models
RUN chmod 755 /usr/local/bin/llama-server /usr/local/bin/start.sh /usr/local/bin/supervisor.py /usr/local/bin/stage-models && mkdir -p /models /outputs /tmp/sglang-cache
EXPOSE 30000
ENTRYPOINT ["/usr/local/bin/start.sh"]
