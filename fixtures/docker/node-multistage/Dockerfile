FROM node:20.18.1-alpine3.20 AS build
WORKDIR /app
COPY fixtures/npm/package.json fixtures/npm/package-lock.json ./
ARG PSE_PROXY
RUN npm ci --ignore-scripts --no-audit --no-fund

FROM node:20.18.1-alpine3.20
WORKDIR /app
COPY --from=build /app/node_modules ./node_modules
CMD ["node", "-e", "console.log('docker-node-multistage-ok')"]
