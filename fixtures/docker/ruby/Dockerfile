FROM ruby:3.3.6-slim-bookworm AS build
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends build-essential && rm -rf /var/lib/apt/lists/*
COPY fixtures/bundler/Gemfile ./
ARG PSE_PROXY
RUN gem install bundler -v 2.5.23 --no-document && bundle install

FROM ruby:3.3.6-slim-bookworm
COPY --from=build /usr/local/bundle /usr/local/bundle
RUN useradd --create-home appuser
USER appuser
CMD ["ruby", "-e", "require 'rack'; puts 'docker-ruby-ok'"]
