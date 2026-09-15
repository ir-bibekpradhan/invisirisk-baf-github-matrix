FROM composer:2.10.3 AS build
WORKDIR /app
COPY fixtures/composer/composer.json ./
ARG PSE_PROXY
RUN composer install --no-interaction --no-scripts --prefer-dist --no-security-blocking

FROM php:8.3.14-cli-bookworm
WORKDIR /app
COPY --from=build /app/vendor ./vendor
RUN useradd --create-home appuser
USER appuser
CMD ["php", "-r", "require 'vendor/autoload.php'; echo 'docker-php-ok'.PHP_EOL;"]
