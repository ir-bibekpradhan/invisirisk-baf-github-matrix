ARG BASE_IMAGE
FROM ${BASE_IMAGE}
ARG PSE_PROXY
RUN if command -v apk >/dev/null 2>&1; then apk add --no-cache curl; \
    elif command -v apt-get >/dev/null 2>&1; then apt-get update && apt-get install -y --no-install-recommends curl && rm -rf /var/lib/apt/lists/*; \
    elif command -v dnf >/dev/null 2>&1; then dnf install -y curl && dnf clean all; \
    else echo "No supported OS package manager" >&2; exit 1; fi
CMD ["curl", "--version"]
