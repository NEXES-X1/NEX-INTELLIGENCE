FROM rust:1-bookworm AS builder
WORKDIR /src
COPY NEX-INTELLIGENCE-RUST.zip /tmp/project.zip
RUN apt-get update && apt-get install -y --no-install-recommends unzip \
    && unzip -t /tmp/project.zip \
    && unzip -q /tmp/project.zip -d /src \
    && rm -f /tmp/project.zip \
    && rm -rf /var/lib/apt/lists/*
WORKDIR /src/nex-intelligence
RUN sed -i '/        match result {/,/        return Ok(());/c\        match result {\n            Ok(value) => tracing::info!("Scheduled run result: {value}"),\n            Err(error) => {\n                tracing::error!("Scheduled run failed: {error}");\n                return Err(std::io::Error::other(error).into());\n            }\n        }\n        return Ok(());' src/main.rs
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
