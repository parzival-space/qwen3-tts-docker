FROM docker.io/nvidia/cuda:13.3.0-cudnn-devel-ubuntu24.04

# add dependencies
RUN DEBIAN_FRONTEND=noninteractive apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y curl sox \
    && rm -rf /var/lib/apt/lists/*

EXPOSE 8100/tcp
VOLUME /app

ENV MODEL=Qwen3-TTS-12Hz-1.7B
ENV MODE=base
ENV HOST=0.0.0.0
ENV PORT=8100

ADD entrypoint.sh /entrypoint.sh
WORKDIR /app
CMD ["/bin/bash", "/entrypoint.sh"]