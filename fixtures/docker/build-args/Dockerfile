FROM node:20.18.1-bookworm-slim
ARG APP_ENV=unknown
ENV APP_ENV=${APP_ENV}
WORKDIR /app
COPY fixtures/npm/package.json fixtures/npm/package-lock.json ./
ARG PSE_PROXY
RUN npm ci --ignore-scripts --no-audit --no-fund
CMD ["sh", "-c", "test \"$APP_ENV\" = stage && echo docker-build-args-ok"]
