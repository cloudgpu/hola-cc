# Demo UI and Weather Backend

A React-based demo UI that proxies weather API requests to a Python backend, both served through a single endpoint via Docker Compose.

## Quick Start

```bash
docker compose up --build -d
```

This builds both images (backend first) and starts them in detached mode. Only the UI publishes host port 9012.

## Access

Open the UI in your browser:

```
http://localhost:9012
```

Or query the weather endpoint directly:

```bash
curl http://localhost:9012/weather?city=London
```

Without a `city` parameter, the endpoint returns HTTP 400 with JSON:

```bash
curl -i http://localhost:9012/weather
```

## Shutdown

```bash
docker compose down
```

## Architecture

- **weather-backend** — Python/Tornado server on internal port 8000. Fetches weather data from [wttr.in](https://wttr.in). Not exposed on the host network.
- **ui** — Nginx serves the built React SPA on internal port 80. Reverse-proxies `/weather` requests to `weather-backend` so all traffic reaches the user through `localhost:9012`.

## Dependencies

The weather backend depends on outbound network access to **wttr.in**. If the host or container cannot reach wttr.in, weather queries will fail. The missing-city error (`/weather` without `?city=`) works independently of external services.
