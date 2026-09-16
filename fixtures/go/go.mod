module github.com/invisirisk/baf-fixture-go

go 1.23

require (
  github.com/google/uuid v1.6.0
  github.com/gorilla/mux v1.8.1
  github.com/pkg/errors v0.9.1
  // Intentionally vulnerable historical version for BAF detection tests
  github.com/dgrijalva/jwt-go v3.2.0+incompatible
  golang.org/x/net v0.7.0
  golang.org/x/text v0.3.7
)
