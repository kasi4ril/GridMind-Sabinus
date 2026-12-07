# Go Toolchain and Dependencies

## Verified project environment

| Component | Version |
|---|---|
| Go | 1.26.8 |
| Chi HTTP router | 5.5.0 |
| golangci-lint | 2.15.0 |

## Tooling responsibilities

- `gofmt`: formats Go source code.
- `go vet`: checks Go code for suspicious constructs.
- `golangci-lint`: runs configured Go static-analysis checks.
- `go test`: executes automated Go tests.
- `go build`: verifies that application packages compile.

## Standard verification commands

Run from the repository root:

    gofmt -w ./cmd ./internal
    go test -count=1 ./...
    go vet ./...
    "$(go env GOPATH)/bin/golangci-lint" run
    go build ./...

## Dependency management

- Dependencies are declared in `go.mod`.
- Dependency checksums are recorded in `go.sum`.
- Review dependency versions before upgrading.
- Avoid unpinned dependencies.
