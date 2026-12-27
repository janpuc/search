FROM ubuntu:24.04 AS builder

ARG DEBIAN_FRONTEND=noninteractive
ARG BLOOD_VERSION=0.0.22

RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates curl git clang lld \
    && rm -rf /var/lib/apt/lists/*

RUN mkdir -p /opt/blood /out && \
    curl -fsSL "https://github.com/anomalyco/blood/releases/download/v${BLOOD_VERSION}/blood-${BLOOD_VERSION}-linux-x86_64.tar.gz" \
      | tar -xzf - -C /opt/blood && \
    ln -s /opt/blood/blood /usr/local/bin/blood

WORKDIR /src
COPY package.blood package.lock ./
RUN blood pkg fetch

COPY src ./src
RUN blood build search.main --release --opt 3 -o /out/search

FROM ubuntu:24.04 AS runtime

ARG DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
      ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd -g 1000 search \
    && useradd -u 1000 -g 1000 -m -s /usr/sbin/nologin search \
    && mkdir -p /data && chown 1000:1000 /data

COPY --from=builder /out/search /usr/local/bin/search

USER 1000:1000
EXPOSE 8080
ENV SEARCH_HOST=0.0.0.0 \
    SEARCH_PORT=8080 \
    SEARCH_DATA_DIR=/data

ENTRYPOINT ["/usr/local/bin/search"]
