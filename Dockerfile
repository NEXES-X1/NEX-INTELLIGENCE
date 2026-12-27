FROM rust:1-bookworm AS builder
WORKDIR /src
COPY source.zip.b64 /tmp/source.zip.b64
RUN apt-get update && apt-get install -y --no-install-recommends unzip     && base64 -d /tmp/source.zip.b64 > /tmp/source.zip     && unzip -q /tmp/source.zip -d /src     && rm -f /tmp/source.zip /tmp/source.zip.b64     && rm -rf /var/lib/apt/lists/*
WORKDIR /src/nex-intelligence
RUN cargo build --release

FROM debian:bookworm-slim AS runtime
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/ \
    && useradd --system --uid 10001 --create-home nex
WORKDIR /app
COPY --from=builder /src/nex-intelligence/target/release/nex-intelligence /app/nex-intelligence
COPY --from=builder /src/nex-intelligence/web /app/web
RUN chown -R nex:nex /app
USER nex
ENV PORT=10000
ENV WEB_DIR=/app/web
ENV RUST_LOG=info
EXPOSE 10000
CMD ["/app/nex-intelligence", "serve"]
