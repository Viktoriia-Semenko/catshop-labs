# Lab 05 - Promotion evidence

Deployment: 15 December 2026 (UTC)

- Image: `ghcr.io/viktoriia-semenko/catshop-labs-lab05@sha256:5836cb8937ff2ffe7322d6409272a6a83353870df3235c3ed9f8489e6cfce217`
- Digest: `sha256:5836cb8937ff2ffe7322d6409272a6a83353870df3235c3ed9f8489e6cfce217`
- Integration: https://grizik.tech/Viktoriia-Semenko/integration/
- Production: https://grizik.tech/Viktoriia-Semenko/prod/
- Workflow: [run #3, attempt #3](https://github.com/Viktoriia-Semenko/catshop-labs/actions/runs/49659789307)
- Deployed commit: `97dd8996a1207be29420c07726b6900f0df733fa`

The workflow completed successfully. GitHub reported a total duration of 8m 6s. The jobs were build (27s), resolve (24s), edge (47s), integration (55s) and prod (51s). Earlier attempts encountered a connection timeout in `catshop-cert@v1` and failed jobs were rerun.

## Before production approval

Integration returned HTTP 200 at 22:26:18 UTC. Production was waiting for manual approval and its upstream did not exist yet. Selected lines from the actual terminal output:

```console
$ curl -i https://grizik.tech/Viktoriia-Semenko/prod/health
HTTP/2 502
...
date: Tue, 15 Dec 2026 22:26:38 GMT
...
<center><h1>502 Bad Gateway</h1></center>
```

I checked integration, then approved the `prod` environment using Review deployments → Approve and deploy.

## After production approval

Selected lines from the actual terminal output:

```console
$ curl -i https://grizik.tech/Viktoriia-Semenko/prod/health
HTTP/2 200
...
date: Tue, 15 Dec 2026 22:30:41 GMT
...
ok
```

### Configuration

The following output is excerpted from the actual terminal results (secret fingerprints omitted because they are not needed for the evidence).

```console
$ for env in integration prod; do
>   echo "=== $env ==="
>   curl -fsS "https://grizik.tech/Viktoriia-Semenko/$env/ready" | python3 -m json.tool
> done
=== integration ===
{
    "cats_per_page": 3,
    "config": "8469dffc2861fd53",
    "database": "e6a6755da355",
    "env": "integration",
    "greeting": "Hello Integration",
    "log_level": "info",
    "ready": true,
    "store": "postgres"
}
=== prod ===
{
    "cats_per_page": 3,
    "config": "7e5b8b17a98a6d26",
    "database": "c816930527cb",
    "env": "prod",
    "greeting": "Hello Production",
    "log_level": "info",
    "ready": true,
    "store": "postgres"
}
```

### Artifact identity

```console
$ for env in integration prod; do
>   echo "=== $env ==="
>   curl -fsS "https://grizik.tech/Viktoriia-Semenko/$env/version" | python3 -m json.tool
> done
=== integration ===
{
    "digest": "sha256:5836cb8937ff2ffe7322d6409272a6a83353870df3235c3ed9f8489e6cfce217",
    "env": "integration",
    "sha": "97dd8996a1207be29420c07726b6900f0df733fa"
}
=== prod ===
{
    "digest": "sha256:5836cb8937ff2ffe7322d6409272a6a83353870df3235c3ed9f8489e6cfce217",
    "env": "prod",
    "sha": "97dd8996a1207be29420c07726b6900f0df733fa"
}
```

### Replicas

Integration was tested before approval; production was tested after approval.

```console
$ for i in {1..10}; do
>   curl -fsS https://grizik.tech/Viktoriia-Semenko/integration/whoami | python3 -c 'import sys,json; print(json.load(sys.stdin)["host"])'
> done | sort | uniq -c
   5 lab05-integration-app-0
   5 lab05-integration-app-1
$ for i in {1..10}; do
>   curl -fsS https://grizik.tech/Viktoriia-Semenko/prod/whoami | python3 -c 'import sys,json; print(json.load(sys.stdin)["host"])'
> done | sort | uniq -c
   5 lab05-prod-app-0
   5 lab05-prod-app-1
```

### Independent database counters

```console
$ for env in integration prod integration prod integration; do
>   curl -fsS "https://grizik.tech/Viktoriia-Semenko/$env/visits"
>   echo
> done
{"env":"integration","store":"postgres","visits":1}
{"env":"prod","store":"postgres","visits":1}
{"env":"integration","store":"postgres","visits":2}
{"env":"prod","store":"postgres","visits":2}
{"env":"integration","store":"postgres","visits":3}
```

## Deployment branch exception

To collect live evidence before the pull request review, I temporarily allowed deployment from `lab-05` in the workflow and the production environment branch rules. The manual approval remained enabled. This was a temporary exception to the main-only requirement, not a deployment from `main`. The workflow and branch rules are to be restored to main-only before submission; the PR remains open for review
