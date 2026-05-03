# ad-smoke

A tiny Go HTTP server with a `/health` endpoint.

## Endpoints

- `GET /health` — returns `{"status":"ok"}`

## Build

```bash
make build
```

## Test

```bash
make test
```

## Run

```bash
go run .
```

The server listens on `:8080`.
