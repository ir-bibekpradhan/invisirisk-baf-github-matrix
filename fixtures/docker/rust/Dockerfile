FROM rust:1.83.0-bookworm AS build
WORKDIR /src
COPY fixtures/cargo/ ./
ARG PSE_PROXY
RUN cargo build --release

FROM debian:12.9-slim
RUN useradd --create-home appuser
COPY --from=build /src/target/release/baf-fixture-cargo /usr/local/bin/baf-fixture
USER appuser
ENTRYPOINT ["/usr/local/bin/baf-fixture"]
