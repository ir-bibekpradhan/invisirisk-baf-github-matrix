FROM python:3.12.8-slim-bookworm AS build
WORKDIR /app
COPY fixtures/pip/requirements.txt ./
ARG PSE_PROXY
RUN python -m pip install --no-cache-dir --prefix=/install -r requirements.txt

FROM python:3.12.8-slim-bookworm
COPY --from=build /install /usr/local
RUN useradd --create-home appuser
USER appuser
CMD ["python", "-c", "from importlib.metadata import version; print('docker-python-ok', version('requests'), version('urllib3'))"]
