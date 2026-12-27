FROM rust:1-bookworm AS builder
RUN apt-get update && apt-get install -y unzip
WORKDIR /src
COPY nex-intelligence-rust-fixed.zip .
RUN unzip -q nex-intelligence-rust-fixed.zip
WORKDIR /src/nex-intelligence
RUN cargo build --release

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y ca-certificates
WORKDIR /app
COPY --from=builder /src/nex-intelligence/target/release/nex-intelligence .
COPY --from=builder /src/nex-intelligence/web web
ENV PORT=10000 WEB_DIR=/app/web RUST_LOG=info
CMD ["/app/nex-intelligence", "serve"]
