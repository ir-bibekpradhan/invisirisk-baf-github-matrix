FROM golang:1.23.4-alpine3.20 AS build
WORKDIR /src
COPY fixtures/go/ ./
ARG PSE_PROXY
RUN go mod download && CGO_ENABLED=0 go build -o /baf-fixture .

FROM gcr.io/distroless/static-debian12:nonroot
COPY --from=build /baf-fixture /baf-fixture
ENTRYPOINT ["/baf-fixture"]
