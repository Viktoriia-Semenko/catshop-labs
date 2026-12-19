# Lab 06 - Catshop metrics

Source: [Course VictoriaMetrics](https://grizik.tech/obs/), 17 December 2026 at 19:26:39 UTC. Each query uses the previous five minutes. I used rate() before summing the two copies in each environment so that counter resets are handled per copy. The results include health checks

## 1. How many server errors occurred per second?

```promql
sum by (env) (
  rate(app_errors_total{student="Viktoriia-Semenko"}[5m])
)
```

| Integration | Production |
|---|---|
| 0 errors/s | 0 errors/s |

Neither environment recorded a 5xx response in this window. A 404 does not increment this counter.

## 2. What was the p95 request duration?

```promql
histogram_quantile(0.95,
  sum by (le, env) (
    rate(app_request_seconds_bucket{student="Viktoriia-Semenko"}[5m])
  )
)
```

| Environment | Query result (seconds) | Approximate p95 (ms) |
|---|---:|---:|
| Integration | 0.0004919643 | 0.492 |
| Production | 0.0005500000 | 0.550 |

I kept le so the query could use the histogram boundaries. Production had the higher estimated p95. The estimates fall on either side of the 0.5 ms boundary. The histogram interpolates within buckets, so this small gap alone does not show that production is consistently slower.

## 3. Which environment had the longer mean request duration?

```promql
1000 * sum by (env) (
  rate(app_request_seconds_sum{student="Viktoriia-Semenko"}[5m])
) / sum by (env) (
  rate(app_request_seconds_count{student="Viktoriia-Semenko"}[5m])
)
```

| Integration | Production |
|---|---|
| 1.053 ms | 2.002 ms |

I divided the total duration rate by the request rate and converted seconds to milliseconds. This gives each request equal weight, even if one copy handles more traffic. Production had the higher mean in this window. A few slow requests can raise the mean above p95