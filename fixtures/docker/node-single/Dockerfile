FROM node:20.18.1-bookworm-slim
WORKDIR /app
COPY fixtures/npm/package.json fixtures/npm/package-lock.json ./
ARG PSE_PROXY
RUN npm ci --ignore-scripts --no-audit --no-fund
CMD ["node", "-e", "console.log('docker-node-single-ok')"]
