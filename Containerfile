# --- Stage 1: Build ---
FROM ubuntu:24.04 AS builder

ENV DEBIAN_FRONTEND=noninteractive
WORKDIR /opt/app

# Install build tools, Node/npm (if building shopfront-react), and C++ dependencies
RUN apt-get update -y && apt-get install -y --no-install-recommends \
    ca-certificates \
    git \
    gcc \
    g++ \
    cmake \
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
    && rm -rf /var/lib/apt/lists/*

# Clone frontend repo
RUN git clone https://github.com/tyqualters/shopfront-react.git

# Copy project source (respecting .dockerignore / .containerignore)
COPY . .

# Configure and compile into /opt/app/build/release just like ./run
RUN cmake -S . -B /opt/app/build/release \
      -DCMAKE_BUILD_TYPE=Release \
      -DBUILD_CTL=OFF \
      -DBUILD_TESTING=OFF && \
    make -C /opt/app/build/release -j"$(nproc)"

# Create public_html link and generate ssl folder if gen_cert.sh exists
RUN mkdir -p /opt/app/build/release/public_html && \
    if [ -d /opt/app/shopfront-react/dist ]; then \
      rm -rf /opt/app/build/release/public_html && \
      ln -s /opt/app/shopfront-react/dist /opt/app/build/release/public_html; \
    elif [ -d /opt/app/shopfront-react ]; then \
      rm -rf /opt/app/build/release/public_html && \
      ln -s /opt/app/shopfront-react /opt/app/build/release/public_html; \
    fi && \
    if [ -f /opt/app/gen_cert.sh ]; then \
      . /opt/app/gen_cert.sh && \
      if [ -d /opt/app/ssl ]; then \
        cp -r /opt/app/ssl /opt/app/build/release/ssl; \
      fi; \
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
    && rm -rf /var/lib/apt/lists/*

# Copy built release directory (binary + public_html + ssl), config, and env script
COPY --from=builder /opt/app/build/release /opt/app/build/release
COPY --from=builder /opt/app/shopfront-react /opt/app/shopfront-react
COPY --from=builder /opt/app/config.yaml /opt/app/config.yaml
COPY --from=builder /opt/app/env.sh /opt/app/env.sh

RUN chmod +x /opt/app/build/release/shopfront /opt/app/env.sh

EXPOSE 8080 4443

ENTRYPOINT ["/bin/bash", "-c", "\
  set -e; \
  if [ -f /opt/app/.env ] && [ -x /opt/app/env.sh ]; then \
    set -a; eval \"$(/opt/app/env.sh /opt/app/.env)\"; set +a; \
  fi; \
  exec env -C /opt/app/build/release ./shopfront -c /opt/app/config.yaml \"$@\"", "--"]
