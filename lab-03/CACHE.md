# Lab 03 - Cache performance

## Experiment

Both runs used the same workflow configuration, Dockerfile, application code and dependencies. The warm run was triggered by an empty commit after the cold run had completed and saved its caches.

## Results

| Metric | Cold run | Warm run |
|---|---:|---:|
| Total workflow duration | 126s | 90s |
| Test job | 21s | 21s |
| Image job | 45s | 20s |
| Docker build step | 21s | 6s |
| Install dependencies | 8s | 8s |
| QA job | 50s | 42s |
| Report job | 6s | 2s |
| Dependency cache | Miss | Hit |

**Cold run:** 2m 6s (126 seconds)

https://github.com/Viktoriia-Semenko/catshop-labs/actions/runs/46633883427

**Warm run:** 1m 30s (90 seconds)

https://github.com/Viktoriia-Semenko/catshop-labs/actions/runs/46636910397

**Time saving:** 36 seconds (28.57%).

Calculation: (126 - 90) / 126 × 100 = 28.57%.

## Dependency cache

The cold run reported a cache miss and saved 7,335,705 bytes. The warm run reported an exact cache hit and successfully restored the same cache.

The cache key includes the runner OS, Python version and a hash of the requirements files. Prefix-based restore keys allow previously downloaded packages to be reused when dependencies change.

The dependency installation step took 8 seconds in both runs, so no measurable improvement was observed for this step.

## Docker layer cache

The Docker build uses `cache-from: type=gha,scope=lab03` and `cache-to: type=gha,scope=lab03,mode=max`.

The warm run reported five cached build operations, including the dependency installation layer.

The Docker build step decreased from 21 seconds to 6 seconds, a reduction of 71.43%.

## Conclusion

The Docker layer cache provided the clearest measured improvement. The overall workflow duration decreased by 28.57%, although runner startup, registry operations and QA execution may also contribute to timing variations.

The virtual environment is not cached because dependencies should be installed in a clean runner environment. Only downloaded Python packages are cached.