FROM debian:trixie-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl git unzip xz-utils \
    && rm -rf /var/lib/apt/lists/*

# Keep in sync with FLUTTER_VERSION in .github/workflows/build.yml
ARG FLUTTER_VERSION=3.47.2
RUN curl -fsSL "https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_${FLUTTER_VERSION}-stable.tar.xz" \
    | tar xJ -C /opt \
    && git config --system --add safe.directory '*'

ENV PATH=/opt/flutter/bin:$PATH PUB_CACHE=/pub-cache
RUN flutter --disable-analytics && flutter --version

WORKDIR /app
ENTRYPOINT ["flutter"]
