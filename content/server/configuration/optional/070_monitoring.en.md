+++
title = "Monitoring"
slug = "monitoring"
weight = 70
description = "Learn how to monitor BOMnipotent Server using its health endpoints and metrics in the Prometheus format."
+++

## Health

BOMnipotent Server offers endpoints that tell whether it is working. They do not need any configuration:

| Endpoint | Succeeds if |
|---|---|
| `/health/live` | The server responds at all. |
| `/health/ready` | The server can handle requests: The database is reachable and up to date, and the server is not shutting down. |
| `/health` | Same as `/health/ready`. |

An endpoint answers with the status code 200 on success, and `/health/ready` with 503 otherwise.

If your container platform restarts containers that fail a check, use `/health/live` for it. A restart does not help if the database is unreachable. Use `/health/ready` to decide whether the server should receive requests.

The server binary can query these endpoints itself, which is how the [docker compose setup]({{% relref "/server/setup/starting/010_docker-compose#composeyaml" %}}) checks the health of the container:
```
bomnipotent_server --health-check https://127.0.0.1:8443/health
```

## Metrics

BOMnipotent Server can provide metrics in the format of [Prometheus](https://prometheus.io/). To activate them, choose a port in your config file:
```toml
[metrics] # This section is optional, without it there are no metrics
port = 9464
address = "127.0.0.1" # Optional, default is "0.0.0.0", meaning all IPv4 addresses
```
The metrics are then available via HTTP at the path `/metrics` of that port. Changing this section requires a restart of the server.

> [!IMPORTANT]
> The metrics are neither encrypted nor access restricted. Make sure that the port is only reachable for the program that collects them.

Inside a container, keep the default address, because the metrics cannot be reached from the outside otherwise. Do not publish the port in your compose file. Instead, add the collecting container to the same docker network, where it can reach the metrics at `http://bomnipotent_server:9464/metrics`.

The following metrics are available:

| Metric | Labels | Meaning |
|---|---|---|
| `http_requests_total` | `method`, `status` | Number of answered requests, without health checks |
| `http_request_duration_seconds` | `method` | Histogram of the response times, without health checks |
| `task_runs_total` | `task`, `result` | Number of runs of [periodic tasks]({{% relref "/server/periodic-tasks" %}}), where the result is `success`, `failure`, or `skipped` if the task was running in [another instance]({{% relref "/server/setup/040_multiple-instances" %}}), or had already run within its period |
| `db_pool_connections` | `state` | Number of open database connections, either `idle` or `used` |
| `db_pool_max_connections` | | Maximum number of database connections |
| `documents` | `kind` | Number of documents in the database, where the kind is `bom`, `csaf`, or `external_csaf` for [downloaded CSAF documents]({{% relref "/server/periodic-tasks/unscheduled/020_download-csafs" %}}) |
| `tls_certificate_expiry_timestamp_seconds` | | When the [TLS certificate]({{% relref "/server/configuration/required/030_tls-config" %}}) in use expires, as a Unix timestamp. Missing if there is none. Available starting with version 2.4.0 |
| `acme_orders_total` | `result` | Number of attempts of this instance to [automatically obtain a TLS certificate]({{% relref "/server/configuration/required/030_tls-config#automatic-certificates" %}}), where the result is `success` or `failure`. Available starting with version 2.4.0 |
