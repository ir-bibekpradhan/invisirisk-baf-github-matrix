# InvisiRisk BAF GitHub Matrix

One private repository and one manually triggered GitHub Actions workflow for exercising the InvisiRisk **Build Application Firewall (BAF)** across meaningful combinations of:

- technology and package manager
- native and Docker build methods
- operating system and container base
- AMD64 and ARM64 architectures
- single-stage, multi-stage, Buildx action, cache, Compose, multi-architecture, build-argument and image-artifact paths

Every matrix variation appears as a separate GitHub Actions job. Every BAF-enabled job starts its own PSE session because GitHub jobs execute on isolated runners. The pinned PSE action's built-in `post` phase runs with `post-if: always()` to flush dependency data and collect terminal job status—even when the workload fails.

## One-time setup

1. Open **Settings → Secrets and variables → Actions** in this repository.
2. Create a repository secret named `IR_API_KEY` containing a stage InvisiRisk application token.
3. Open **Actions → InvisiRisk BAF — Full GitHub Matrix → Run workflow**.

The workflow refuses any IR URL other than:

```text
https://app.stage.invisirisk.com
```

Never put the API key in YAML, a fixture, an artifact or a log.

## Current matrix

### Native package-manager jobs

NPM, pnpm, Yarn, Bun, pip, Poetry, uv, Deno JSR, Deno npm compatibility, Deno URL imports, Deno workspace, Bundler, Maven, Gradle, NuGet, Go modules, Cargo and Composer.

### Runner OS and architecture jobs

- Ubuntu AMD64 (the main native matrix)
- Ubuntu ARM64 (NPM canary)
- Fedora AMD64 container (NPM canary)

### Docker technology jobs

Node/NPM, Python/pip, Ruby/Bundler, Java/Maven, .NET/NuGet, Go modules, Rust/Cargo and PHP/Composer.

### Docker method and topology jobs

- Docker CLI, single-stage and multi-stage
- `docker/build-push-action`
- cold/warm BuildKit cache
- Docker Compose multi-service build
- AMD64 + ARM64 multi-architecture build
- build arguments/environment
- image save/load artifact round trip
- Alpine, Debian, Ubuntu and Rocky Linux base images

## Intentionally vulnerable packages

The fixtures now mix current utility dependencies with exact historical versions that have published OSV records. This allows one run to test package capture and vulnerability mapping, not only successful installation.

See [`fixtures/INTENTIONALLY-VULNERABLE.md`](fixtures/INTENTIONALLY-VULNERABLE.md) for the package/version inventory, example advisories and expected behavior. These packages are test-only and must never be copied into a production application.

## What this first version proves

It proves that every workload can execute while BAF is enabled. The pinned PSE action automatically flushes each job's captured dependency data and terminal job status to the stage IR portal from its guaranteed post phase.

A fully automated assertion that the correct dependencies, SBOM and vulnerabilities appeared in IR requires a supported read-only IR API and stable run correlation identifier. Those were not available in the audited repositories, so this workflow does not pretend that a successful package install alone proves backend correctness.

## Reproducibility and safety

- The PSE action and third-party actions are pinned to commit SHAs.
- The BAF frontend is pinned to the OCI index digest observed when this repository was created.
- Direct fixture dependencies use exact versions.
- Tests use a private repository and a stage endpoint only.
- Permissions are limited to `contents: read`, `actions: read` and `checks: write`.
- `fail-fast` is disabled so one failing variation does not hide the remaining results.
- Parallelism is limited to avoid overloading the stage PSE/IR service.

## Reading the result

One click creates one GitHub workflow run. Matrix entries are individually named, for example:

```text
native-npm-ubuntu-amd64
native-deno-jsr-ubuntu-amd64
docker-python-multistage-debian-amd64
docker-node-multiarch-amd64-arm64
os-rocky-docker-amd64
```

The final `workflow-summary` job always reports the aggregate result. Each variation's own PSE post phase sends its dependency data and terminal job status to IR. Review the matching workflow/build in the stage IR portal after completion.
