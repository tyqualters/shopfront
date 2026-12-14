# --- Stage 1: Build ---
FROM ubuntu:24.04 AS builder

ENV DEBIAN_FRONTEND=noninteractive
WORKDIR /opt/app

# Install C++ build tools and dependencies
RUN apt-get update -y && apt-get install -y --no-install-recommends \
    ca-certificates \
    git \
    gcc \
    g++ \
    cmake \
    curl \
    make \
    uuid-dev \
    zlib1g-dev \
    openssl \
    libssl-dev \
    libmariadb-dev-compat \
    libmariadb-dev \
    libc-ares-dev \
    libbrotli-dev \
    libgtest-dev \
    libhiredis-dev

# Install Node.js (includes npm) from NodeSource
ARG NODE_MAJOR=26
RUN curl -fsSL https://deb.nodesource.com/setup_${NODE_MAJOR}.x | bash - && \
    apt-get install -y --no-install-recommends nodejs && \
    rm -rf /var/lib/apt/lists/* && \
    node --version && npm --version

# Copy project source first (respecting .containerignore / .dockerignore)
COPY . .

# Clone frontend repo if not already present from COPY . .
RUN if [ ! -d /opt/app/shopfront-react ]; then \
      git clone https://github.com/tyqualters/shopfront-react.git /opt/app/shopfront-react; \
    fi

WORKDIR /opt/app/shopfront-react
RUN npm install && \
    npm run build && \
    rm -rf node_modules
WORKDIR /opt/app

# Configure and compile into /opt/app/build/release
RUN cmake -S . -B /opt/app/build/release \
      -DCMAKE_BUILD_TYPE=Release \
      -DBUILD_CTL=OFF \
      -DBUILD_TESTING=OFF && \
    make -C /opt/app/build/release -j"$(nproc)"

# Link public_html and copy ssl directory if gen_cert.sh generates it
RUN rm -rf /opt/app/build/release/public_html && \
    test -d /opt/app/shopfront-react/dist && \
    mv /opt/app/shopfront-react/dist /opt/app/build/release/public_html

RUN if [ -f /opt/app/gen_cert.sh ]; then \
      bash /opt/app/gen_cert.sh && \
      if [ -d /opt/app/ssl ]; then cp -r /opt/app/ssl /opt/app/build/release/ssl; fi; \
    fi

# --- Stage 2: Runtime ---
FROM ubuntu:24.04

LABEL org.opencontainers.image.authors=""
ENV DEBIAN_FRONTEND=noninteractive
WORKDIR /opt/app

# Install ONLY runtime libraries needed by ./shopfront
RUN apt-get update -y && apt-get install -y --no-install-recommends \
    ca-certificates \
    libuuid1 \
    zlib1g \
    libssl3 \
    libmariadb3 \
    libc-ares2 \
    libbrotli1 \
    libhiredis1.1.0 \
    && rm -rf /var/lib/apt/lists/*

# Copy compiled release directory (binary + public_html symlink + ssl), config, and env helper
COPY --from=builder /opt/app/build/release /opt/app/build/release
COPY --from=builder /opt/app/config.yaml /opt/app/config.yaml
COPY --from=builder /opt/app/ssl /opt/app/ssl

RUN chmod +x /opt/app/build/release/shopfront

WORKDIR /opt/app/build/release

EXPOSE 8080 4443

ENTRYPOINT ["./shopfront", "-c", "/opt/app/config.yaml"]
