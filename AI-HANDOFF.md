# AI Handoff: InvisiRisk BAF GitHub Matrix

> **Audience:** The next AI agent or engineer maintaining this repository.
>
> **Purpose:** Explain what was built, why it was designed this way, how the single GitHub Actions workflow operates, what has already been validated, and which invariants must not be broken.
>
> **Snapshot date:** 2026-09-30

---

## 1. Current repository state and previous cloud baseline

| Item | Current value |
|---|---|
| Repository | `ir-bibekpradhan/invisirisk-baf-github-matrix` |
| Visibility | Private |
| Default branch | `main` |
| Workflow file | `.github/workflows/baf-full-matrix.yml` |
| Workflow name | `InvisiRisk BAF - Full GitHub Matrix` |
| Trigger | Five-day scheduled gate plus manual `workflow_dispatch` |
| Required secret | `IR_API_KEY` |
| IR target | Selected at dispatch: dev, stage (default), or production |
| Top-level workflow job groups | 18 |
| BAF test variations | 45 |
| Total jobs in a complete full run | 49: preflight + mirror preparation + mirror consumer check + 45 variations + summary |
| Latest fully cloud-verified commit | `b46a2da` (`Fix Python vulnerable-fixture smoke test`) |
| Last fully verified run | [GitHub Actions run 35048450608](https://github.com/ir-bibekpradhan/invisirisk-baf-github-matrix/actions/runs/35048450608) |
| Last verified run result | 41/41 jobs successful (before the Docker custom-action variation) |
| Last verified PSE setup result | 39/39 successful |
| Last verified PSE automatic post/finalization | 39/39 successful |
| Last verified IR end signals | 39/39 returned HTTP 200 |
| Fatal PSE patterns in final run | 0 |
| GHCR mirror validation | Run `36676836638` seeded all 4 platform manifests; run `36678410293` reused the mirror and independently resolved the exact digest with package-read permission; both full runs were canceled because the repository token returned 401 for deliberately selected stage |

The frontend mirror change addresses repeated scheduled-run failures from Public ECR's anonymous `429 Too Many Requests - Data limit exceeded` response. The mirror seed, persistent reuse, digest preservation, and read-only consumer access are cloud-verified. A full workload validation must use an `IR_API_KEY` valid for the selected endpoint; the current repository secret was observed working for production schedules but returning 401 when branch tests deliberately selected stage.

The 2026-09-28 expansion adds Windows AMD64, Windows ARM64, macOS ARM64,
macOS Intel AMD64, and native Ubuntu ARM64 Docker canaries. It also records and
validates runner architecture evidence in every BAF-enabled variation. These
new combinations require a complete cloud run before they can be described as
verified BAF support.

If the branch has advanced beyond `b46a2da`, treat this document as historical context and verify the current diff before acting.

---

## 2. What this repository is

This is a **GitHub Actions conformance workload** for InvisiRisk's Build Application Firewall.

It consolidates BAF-enabled scenarios that were previously scattered across many repositories. A user clicks **Run workflow** once and selects an approved IR endpoint. GitHub expands the workflow into separately named jobs covering package managers, technology stacks, Docker methods, operating systems, and architectures. Every variation starts its own PSE/BAF session and sends its result to the selected IR environment.

The repository deliberately contains small dependency fixtures instead of full applications. This makes the package traffic understandable and reduces unrelated build failures.

### What it is not

- It is not the existing Cypress/UI automation repository.
- It can target approved IR dev, stage, or production endpoints selected at dispatch.
- It is not a GitLab, Jenkins, Bitbucket, or AWS CodeBuild suite; this phase is GitHub-only.
- It is not a Cartesian product of every stack and every Docker option. It uses meaningful representative combinations.
- It does not contain exploit code.
- It does not yet query IR through a read-only API to assert exact SBOM or vulnerability records.

---

## 3. Terminology

- **IR:** InvisiRisk.
- **BAF:** Build Application Firewall.
- **PSE:** The IR security proxy/data collector started by `invisirisk/pse-action`.
- **Native scenario:** The package manager runs directly on the GitHub runner while PSE is active.
- **Docker scenario:** The outer PSE action runs on the GitHub runner, while the IR BAF BuildKit frontend routes build-time container traffic through PSE.
- **Fixture:** A small isolated directory containing a manifest, optional lockfile, and minimal source code.
- **Variation:** One separately named GitHub Actions job visible in the run UI.

---

## 4. One-click lifecycle

The high-level lifecycle is:

```text
Manual Run workflow click
          |
          v
Selected endpoint/secret preflight
          |
          +----> Mirror pinned BAF frontend once to authenticated GHCR
          |      and verify read-only consumer access/digest
          |
          v
18 native package-manager variations (max 2 at once)
          |
          v
ARM64 + Fedora native canaries
          |
          v
Windows AMD64/ARM64 + macOS ARM64/Intel canaries
          |
          v
9 Docker ecosystem variations (strictly serialized)
          |
          v
Native ARM64 Docker canary
          |
          v
Buildx-action + cache methods
          |
          v
Docker-based custom action
          |
          v
Compose + multi-architecture methods
          |
          v
Build-arguments + image-artifact methods
          |
          v
4 container base-OS variations (strictly serialized)
          |
          v
One-click aggregate summary
```

The workflow is phased because the first test run started many PSE instances simultaneously and overloaded the stage service. That produced intermittent bootstrap `502`, policy-fetch timeout/`403`, PSE readiness timeout, and `/end` failures. Native matrices remain limited to two PSE sessions; the Docker phase is strictly serialized. A separate preparation job mirrors the pinned BAF frontend once to authenticated GHCR so isolated Docker jobs do not repeatedly consume Public ECR's anonymous data-transfer quota.

Downstream phases use expressions like:

```yaml
needs: [preflight, previous-wave]
if: ${{ always() && needs.preflight.result == 'success' }}
```

`always()` means later test waves still run when an earlier variation fails, so one problem does not hide the rest of the matrix. The successful preflight remains mandatory.

---

## 5. Top-level workflow controls

The source of truth is `.github/workflows/baf-full-matrix.yml`.

### Triggering

The workflow supports manual `workflow_dispatch` and a lightweight daily schedule gate that releases the full matrix once every five calendar days. Manual runs launch the full matrix immediately. A full run is expensive because it launches 45 PSE-backed scenarios, including scarce host-platform runners.

The dispatch inputs are:

```yaml
ir_api_url: https://app.stage.invisirisk.com
debug: false
```

`ir_api_url` is a choice limited to the approved dev, stage, and production endpoints; stage is the default. Set `debug` to true only when diagnosing PSE.

### Permissions

The workflow intentionally limits `GITHUB_TOKEN` permissions to:

```yaml
contents: read
actions: read
checks: write
packages: read
```

Do not replace this with `write-all`. Normal jobs receive only package read access. The single `prepare-baf-frontend` job overrides package permission to `write` so it can create or refresh the repository's GHCR mirror.

### Concurrency

```yaml
concurrency:
  group: baf-full-matrix
  cancel-in-progress: false
```

Only one full suite should run at once. It is not canceled automatically because canceling PSE-backed jobs can interrupt finalization and leave incomplete IR records.

### Centralized environment selection

The preflight accepts exactly these targets:

```text
https://app.dev.invisirisk.com
https://app.stage.invisirisk.com
https://app.invisirisk.com
```

The `preflight` job rejects any other URL and rejects a missing `IR_API_KEY` secret. The key is stored once as a repository Actions secret and is never placed in workflow-wide environment variables. Never weaken these checks into warnings.

### Pinned BAF frontend and authenticated mirror

The source of truth remains this pinned OCI index digest:

```text
public.ecr.aws/w3c0c0n7/invisirisk/baf-buildkit@sha256:7e3e051a0e9e26b09043b421742f33b83ffaa0cf4f47a957152b6e17571a2249
```

`prepare-baf-frontend` copies that multi-architecture index once to:

```text
ghcr.io/ir-bibekpradhan/invisirisk-baf-github-matrix:baf-buildkit-7e3e051a
```

It verifies that the GHCR index digest is still `sha256:7e3e051a...` before reuse. The separate `verify-baf-frontend` job then authenticates with package-read permission and resolves the same digest, matching the permission available to normal Docker jobs. Every Docker job logs into GHCR with its short-lived repository `GITHUB_TOKEN` and uses the mirror. The Docker phase is strictly serialized. This design avoids Public ECR's anonymous `429 Too Many Requests - Data limit exceeded` response, which persisted despite 30/60-second retries and a serialized ecosystem matrix.

The source digest was resolved from `baf-buildkit:latest` on 2026-09-15. Keep both source and mirror tag/digest aligned when deliberately validating a new frontend candidate.

---

## 6. PSE action contract

Every BAF variation invokes this exact action commit:

```text
invisirisk/pse-action@1b65605f8d71a0c840878bc90ba262fe7bf7ed2b
```

The pinned action's `action.yml` uses:

```text
main: src/index.js
post: src/post.js
post-if: always()
```

This matters because the current action handles finalization automatically. The historical `cleanup: "true"` and `send_job_status: "true"` inputs are deprecated and do nothing. Do not reintroduce duplicate manual cleanup steps copied from older repositories.

Each invocation supplies:

- `api_url`
- `app_token`
- stable `job_identifier`
- readable `job_label`
- scenario-specific `workdir`
- `collect_dependencies`
- `collect_job_status`
- optional debug flag

GitHub provides matrix metadata automatically through the action's default `matrix_obj` input.

### Readiness guard

The PSE action was observed continuing after an internal binary setup failure. The next build step then failed with an unrelated `PSE_PROXY_IP: unbound variable` message. To expose the real fault, every PSE call is followed by **Validate BAF readiness**.

The guard requires:

1. Non-empty `PSE_PROXY_IP`.
2. Non-empty and readable `PSE_CA_CERT_PATH`.
3. The selected control-plane host in `NO_PROXY` and `no_proxy`.

Do not remove this guard. If a new top-level PSE call is added, copy the guard with it and update the expected count in validation.

### IR control-plane self-proxy bypass

The downloaded PSE bootstrap was observed exporting a production-only bypass:

```text
NO_PROXY=app.invisirisk.com,localhost,127.0.0.1
```

That omitted non-production endpoints. Policy and `/end` requests could therefore loop through PSE, contributing to timeout/HTTP 000 failures. The workflow globally lists all approved IR hosts, then reasserts the selected host in both uppercase and lowercase forms through `$GITHUB_ENV` after PSE setup.

Do not define both `NO_PROXY` and `no_proxy` as keys in the same YAML `env` mapping: GitHub treats them as duplicate keys. Only `NO_PROXY` is defined globally; both are written at runtime.

---

## 7. Native matrix: 18 jobs

The `native` job uses an explicit `matrix.include` list. Every item supplies `id`, `runtime`, `path`, and `command`.

| Job ID | Fixture | Main behavior |
|---|---|---|
| `native-npm-ubuntu-amd64` | `fixtures/npm` | Frozen `npm ci`, scripts/audit disabled |
| `native-pnpm-ubuntu-amd64` | `fixtures/pnpm` | Frozen pnpm install, scripts disabled |
| `native-yarn-ubuntu-amd64` | `fixtures/yarn` | Immutable Yarn 4 install, build scripts skipped |
| `native-bun-ubuntu-amd64` | `fixtures/bun` | Bun install with scripts disabled |
| `native-pip-ubuntu-amd64` | `fixtures/pip` | Installs listed direct packages with `--no-deps` |
| `native-poetry-ubuntu-amd64` | `fixtures/poetry` | Installs from checked-in Poetry lock with `--sync` |
| `native-uv-ubuntu-amd64` | `fixtures/uv` | Uses system environment and native TLS for PSE CA trust |
| `native-deno-jsr-ubuntu-amd64` | `fixtures/deno-jsr` | JSR plus npm compatibility imports |
| `native-deno-npm-ubuntu-amd64` | `fixtures/deno-npm` | Deno `npm:` dependencies |
| `native-deno-url-ubuntu-amd64` | `fixtures/deno-url` | Legacy `deno.land` URL imports plus npm entries |
| `native-deno-workspace-ubuntu-amd64` | `fixtures/deno-workspace` | Two-package Deno workspace |
| `native-bundler-ubuntu-amd64` | `fixtures/bundler` | Exact Ruby gems through Bundler |
| `native-maven-ubuntu-amd64` | `fixtures/maven` | Offline dependency resolution and package build |
| `native-gradle-ubuntu-amd64` | `fixtures/gradle` | Dependency graph and Java build with Gradle 8.12 |
| `native-nuget-ubuntu-amd64` | `fixtures/nuget` | .NET restore and build |
| `native-go-modules-ubuntu-amd64` | `fixtures/go` | Module download, checksum verification, build |
| `native-cargo-ubuntu-amd64` | `fixtures/cargo` | Cargo fetch and build |
| `native-composer-ubuntu-amd64` | `fixtures/composer` | Composer install with test-only advisory blocking bypass |

### Why runtime setup happens before PSE

Node, Python, Deno, Ruby, Java, .NET, Go, Rust, PHP and helper package-manager installations happen before PSE starts. This prevents toolchain bootstrap traffic from being mixed with the application fixture's dependency traffic.

### pnpm special handling

Do not switch pnpm back to the Node 20 bundled Corepack without testing it. The first run failed because that Corepack contained an outdated package-signing key. The workflow installs exact `pnpm@9.15.9` globally before PSE instead.

### uv special handling

uv uses its own TLS stack by default. Under PSE it failed with `UnknownIssuer`. The workflow uses `uv pip install --native-tls` so it reads the runner's PSE-updated native certificate store.

### Composer special handling

Composer 2.10 blocks packages with active security advisories by default. This repository intentionally installs vulnerable Guzzle, so the fixture uses:

```text
--no-security-blocking
```

This flag is test-only and must never be copied into a production build.

### Native dependency collection

Native jobs set:

```yaml
collect_dependencies: "true"
workdir: <exact fixture directory>
```

The narrow workdir prevents a native job from scanning every other ecosystem in this monorepo.

---

## 8. Native OS and architecture canaries: 6 jobs

After the main native matrix:

1. `native-npm-ubuntu-arm64` runs the expanded NPM fixture on the GitHub-hosted ARM64 runner.
2. `native-npm-windows-amd64` runs the NPM fixture on the standard Windows X64 runner.
3. `native-npm-windows-arm64` runs the NPM fixture on the Windows ARM64 runner.
4. `native-npm-macos-arm64` runs the NPM fixture on the standard Apple Silicon runner.
5. `native-npm-macos-intel-amd64` runs the NPM fixture on the Intel macOS runner.
6. `native-npm-fedora-amd64` runs the expanded NPM fixture inside a Fedora 41 job container.

These isolate architecture and runner operating-system behavior without multiplying every package manager by every operating system.

Every BAF-enabled job calls the local `architecture-evidence` composite action
before PSE starts. It records `RUNNER_OS`, `RUNNER_ARCH`, and `uname -m`; Docker
jobs also record the Docker server architecture and Buildx platforms. A mismatch
between the declared scenario and GitHub's assigned runner fails the job before
the result can be mislabeled in IR.

---

## 9. Docker ecosystem matrix: 9 jobs

| Job ID | Dockerfile | Main distinction |
|---|---|---|
| `docker-node-single-debian-amd64` | `fixtures/docker/node-single/Dockerfile` | Single-stage Node/NPM |
| `docker-node-multistage-alpine-amd64` | `fixtures/docker/node-multistage/Dockerfile` | Multi-stage Alpine Node |
| `docker-python-multistage-debian-amd64` | `fixtures/docker/python/Dockerfile` | Multi-stage Python with historical vulnerable packages |
| `docker-ruby-multistage-nonroot-amd64` | `fixtures/docker/ruby/Dockerfile` | Multi-stage Ruby, non-root final user |
| `docker-maven-multistage-debian-amd64` | `fixtures/docker/maven/Dockerfile` | Maven build, JRE runtime |
| `docker-dotnet-multistage-debian-amd64` | `fixtures/docker/dotnet/Dockerfile` | .NET SDK build, runtime-only final image |
| `docker-go-multistage-distroless-amd64` | `fixtures/docker/go/Dockerfile` | Go build with distroless runtime |
| `docker-rust-multistage-nonroot-amd64` | `fixtures/docker/rust/Dockerfile` | Cargo build, non-root Debian runtime |
| `docker-composer-multistage-debian-amd64` | `fixtures/docker/php/Dockerfile` | Composer build, PHP runtime |

All jobs execute the same core pattern:

```bash
proxy="${PSE_PROXY:-http://${PSE_PROXY_IP}:3128}"
docker build \
  --file "$DOCKERFILE" \
  --build-arg "BUILDKIT_SYNTAX=${BAF_FRONTEND}" \
  --build-arg "PSE_PROXY=${proxy}" \
  --secret "id=pse-ca,src=${PSE_CA_CERT_PATH}" \
  .
```

The CA is a BuildKit secret, not a normal build argument or copied source file. It must not be retained in the final image.

Each final image is smoke-tested with `docker run --rm`.

### Python Docker smoke-test design

The fixture intentionally contains `requests==2.19.1` and `urllib3==1.23`. That historical pair installs but is not compatible when imported under Python 3.12. The image therefore verifies package presence through `importlib.metadata.version()` rather than importing vulnerable code. BAF still observes the installation and exact versions.

### Docker dependency collection

Docker jobs set:

```yaml
collect_dependencies: "false"
```

This is intentional. The BAF BuildKit frontend captures in-container dependency traffic. Enabling filesystem collection at the repository root would scan unrelated fixtures and contaminate the Docker variation's result.

---

## 10. Docker method, architecture and topology jobs: 8 jobs

These are separate top-level jobs because they need different GitHub action/setup structures.

### `docker-node-native-ubuntu-arm64`

Runs the Node single-stage Docker fixture on an actual Ubuntu ARM64 GitHub-hosted
runner and builds explicitly for `linux/arm64`. This is distinct from the QEMU
multi-architecture scenario, which runs on an AMD64 host.

### `docker-build-push-action-node-amd64`

Uses pinned `docker/setup-buildx-action` and `docker/build-push-action`, loads the image locally, then runs it. This validates action-based builds rather than only the Docker CLI.

### `docker-buildkit-cache-cold-warm-amd64`

Runs two builds:

1. Cold local cache export.
2. Warm build importing that cache.

The second build should complete largely from cache. This checks BAF behavior when there is little or no new package download traffic.

### `docker-custom-action-npm-amd64`

Runs the local Docker-based action in `.github/actions/baf-docker-smoke`. The action container downloads exact vulnerable NPM package tarballs through PSE and validates its staged PSE CA certificate. The workflow invokes it for `lodash@4.17.11` and `node-fetch@2.6.0`, then removes the staged certificate with `if: always()`.

### `docker-compose-node-python-amd64`

Uses `fixtures/docker/compose/compose.json` to build and run Node and Python services in one Compose topology. It always removes Compose resources.

The file is JSON—not YAML—so the repository still has only one GitHub workflow YAML.

### `docker-node-multiarch-amd64-arm64`

Uses QEMU and Buildx to build AMD64 and ARM64 into an OCI archive. It validates that the archive exists; it does not push an image.

### `docker-build-args-environment-amd64`

Passes both application build arguments (`APP_ENV=stage`) and BAF arguments, then checks the application argument inside the container.

### `docker-image-artifact-roundtrip-amd64`

Builds an image, saves it to a tar file, removes it locally, reloads it, and runs it. The tar remains runner-local and is not uploaded as a GitHub artifact.

---

## 11. Container base-OS matrix: 4 jobs

`fixtures/docker/os-matrix/Dockerfile` is parameterized by `BASE_IMAGE`.

The matrix covers:

| Job ID | Base image | Package family exercised |
|---|---|---|
| `os-alpine-docker-amd64` | `alpine:3.20` | APK |
| `os-debian-docker-amd64` | `debian:12.9-slim` | APT |
| `os-ubuntu-docker-amd64` | `ubuntu:22.04` | APT |
| `os-rocky-docker-amd64` | `rockylinux:8` | DNF |

Each image installs `ca-certificates`, `curl`, `git`, and `jq` through its native OS package manager. This validates BAF TLS and package-download behavior across APK, APT, and DNF families.

Do not change Rocky to `rockylinux:8.10`; that tag was checked and did not resolve. `rockylinux:8` is the working tag.

---

## 12. Summary job

`workflow-summary` uses `if: always()` and depends on every top-level group.

It writes a job-group result table to `$GITHUB_STEP_SUMMARY`. If any dependency result is not `success`, it exits nonzero so the overall run is visibly red.

The summary sees top-level matrix groups, not each expanded matrix cell. Individual variation results remain visible in the GitHub job list and IR.

The summary job itself does not start PSE. Each of the 45 variations owns its own PSE lifecycle and IR finalization.

---

## 13. Fixture organization

```text
fixtures/
├── npm/                 package.json + package-lock.json
├── pnpm/                package.json + pnpm-lock.yaml
├── yarn/                package.json + yarn.lock
├── bun/                 package.json
├── pip/                 requirements.txt
├── poetry/              pyproject.toml + poetry.lock
├── uv/                  requirements.txt
├── deno-jsr/            deno.json + source
├── deno-npm/            deno.json + source
├── deno-url/            deno.json + source
├── deno-workspace/      root and package deno.json files + source
├── bundler/             Gemfile
├── maven/               pom.xml
├── gradle/              build.gradle + settings.gradle
├── nuget/               csproj + Program.cs
├── go/                  go.mod + go.sum + main.go
├── cargo/               Cargo.toml + source
├── composer/            composer.json
└── docker/              Docker method/ecosystem fixtures
```

There are 4-9 direct packages or imports in each ecosystem fixture. NPM, pnpm, Yarn and Poetry have generated lockfiles; Go has a checksum file. Other manifests use exact direct versions even where a lock generator was unavailable locally.

`pnpm-lock.yaml` is a package-manager lockfile. “One YAML” in this project means one **workflow YAML**, not that package managers are forbidden from using YAML lockfiles.

---

## 14. Intentionally vulnerable dependencies

See `fixtures/INTENTIONALLY-VULNERABLE.md` for the source-of-truth list and example advisory IDs.

The current historical test packages include:

- NPM: lodash and minimist
- PyPI: requests and urllib3
- RubyGems: rack
- Maven/Gradle: log4j-core and commons-collections
- NuGet: Newtonsoft.Json
- Go: golang.org/x/net
- Cargo: time
- Composer: Guzzle

Candidate versions were checked against OSV on 2026-09-15. Vulnerability counts may increase as records and aliases evolve.

### Safety rules

- Do not add exploit code.
- Use public historical package versions only.
- Use exact versions.
- Disable package lifecycle scripts where the package manager supports it.
- Do not execute a vulnerable package merely to prove installation; inspect metadata or run unrelated safe source code.
- Keep this repository private and use only an endpoint in the dispatch allowlist.
- Document each vulnerable addition with ecosystem, exact version, advisory evidence, and fixture paths.
- Check package-manager-native security blocking before the full run.

---

## 15. Action and toolchain pins

The workflow pins third-party actions to 40-character commits. Human-readable version comments are informational.

Key pins include:

- PSE action: `1b65605f8d71a0c840878bc90ba262fe7bf7ed2b`
- Checkout: `11d5960a326750d5838078e36cf38b85af677262`
- Setup Node: `49933ea5288caeca8642d1e84afbd3f7d6820020`
- Setup Python: `a26af69be951a213d495a4c3e4e4022e16d87065`
- Setup Deno: `22d081ff2d3a40755e97629de92e3bcbfa7cf2ed`
- Setup Bun: `0c5077e51419868618aeaa5fe8019c62421857d6`
- Setup Java: `cf277c60eb25467037889841efdb72551f06f6c3`
- Setup .NET: `67a3573c9a986a3f9c594539f4ab511d57bb3ce9`
- Setup Go: `40f1582b2485089dde7abd97c1529aa768e1baff`
- Setup Buildx: `8d2750c68a42422c14e847fe6c8ac0403b4cbd6f`
- Setup QEMU: `c7c53464625b32c7a7e944ae62b3e17d2b600130`
- Docker build/push: `10e90e3645eae34f1e60eeb005ba3a3d33f178e8`

Toolchain versions are also explicit in the workflow. Do not replace action pins with mutable `@latest`, `@main`, `@develop`, or feature branches.

---

## 16. Failure history and why the current design exists

### Initial implementation

Commit `d7f540b` created the repository and matrix.

Initial run `34936757204` produced 29 passing variations and 10 failing variations. The aggregate summary also failed as intended.

Four failures were test-harness issues:

1. **pnpm:** Node 20 Corepack signing key mismatch.
2. **Go:** Missing `go.sum` entry.
3. **uv:** Unknown PSE certificate issuer because uv was not using native TLS.
4. **Composer:** Current Composer security policy blocked the intentionally vulnerable package.

Six failures were PSE/stage lifecycle issues:

- Intermittent bootstrap HTTP 502.
- PSE policy fetch timeout and intermittent 403.
- PSE readiness timeout.
- PSE action continuing after failed binary setup.
- Missing `PSE_PROXY_IP` after partial setup.
- `/end` finalization failures/HTTP 000.

Commit `ce74875` fixed the tooling issues, added readiness validation, lowered matrix concurrency, phased the DAG, and added the stage self-proxy bypass.

GitHub then rejected that revision because top-level YAML contained both `NO_PROXY` and `no_proxy`; GitHub compares environment keys case-insensitively. Commit `1862d62` corrected it.

Baseline run `34939245377` then passed all 41 jobs, with all 39 PSE setup and finalization steps successful.

### Expanded vulnerable fixtures

Commit `bf9fdd3` expanded package sets and added the documented vulnerable versions.

Run `34951826881` had two variation failures, both the same underlying issue:

- Python Docker smoke test imported the historical requests/urllib3 pair under Python 3.12.
- Docker Compose invoked the same Python image.

Package installation and IR HTTP-200 finalization had succeeded. Only the runtime import was incompatible.

Commit `b46a2da` changed the smoke test to inspect package versions via `importlib.metadata` instead of importing vulnerable code.

Final run `35048450608` passed all 41 jobs and produced 39 successful IR HTTP-200 end confirmations.

---

## 17. How to run it

1. Confirm the repository secret `IR_API_KEY` exists and is valid for the environment you intend to select. Never print or retrieve its value.
2. Open GitHub Actions.
3. Select **InvisiRisk BAF - Full GitHub Matrix**.
4. Select **Run workflow** on `main`.
5. Select dev, stage, or production; stage is the default.
6. Leave debug disabled for normal runs.
7. Wait for `One-click matrix result`.
8. Inspect the corresponding run in the selected IR portal.

CLI equivalent for an authorized maintainer:

```powershell
gh workflow run baf-full-matrix.yml `
  --repo ir-bibekpradhan/invisirisk-baf-github-matrix `
  --ref main `
  -f ir_api_url=https://app.stage.invisirisk.com `
  -f debug=false
```

Never trigger it against an uncommitted or unpushed local revision.

---

## 18. How to add a native scenario

1. Create a new isolated directory under `fixtures/`.
2. Use exact direct dependency versions.
3. Generate and commit the ecosystem lockfile when supported.
4. Add one unique `matrix.include` entry under `jobs.native`.
5. Follow ID format:

```text
native-<package-manager-or-runtime>-<os>-<architecture>
```

6. Add or reuse a conditional toolchain setup step **before** PSE.
7. Keep PSE `workdir` pointed at the exact fixture.
8. Keep `collect_dependencies: "true"`.
9. Ensure the workload uses the lockfile and fails on drift.
10. Keep `max-parallel: 2`.
11. Update this handoff's counts and native table.
12. Run the entire workflow and verify PSE setup/post counts equal the new number of variations.

Do not run two package managers in one fixture directory. That makes dependency attribution ambiguous.

---

## 19. How to add a Docker scenario

1. Add a Dockerfile under `fixtures/docker/<scenario>/`.
2. Reuse one isolated ecosystem manifest where possible.
3. Ensure dependency installation happens during the Docker build.
4. Add a unique matrix entry or top-level method job.
5. Pass all three BAF inputs:

```text
BUILDKIT_SYNTAX
PSE_PROXY
pse-ca BuildKit secret
```

6. Keep `collect_dependencies: "false"` for the outer PSE action.
7. Add a safe runtime smoke test.
8. Do not copy the PSE CA, token, proxy variables, or `/tmp` PSE files into the final image.
9. If adding a top-level job, add it to the phased DAG and to `workflow-summary.needs`.
10. Add the standard readiness guard after the PSE action.
11. Keep Docker execution strictly serialized. Docker matrices use `max-parallel: 1`; top-level Docker jobs form one dependency chain. Native-only matrices may remain at two.
12. Verify both AMD64 and ARM64 only where architecture is the scenario's purpose.

---

## 20. Validation checklist for future changes

Before commit:

- [ ] YAML parses.
- [ ] Every fixture path exists.
- [ ] All scenario IDs are unique.
- [ ] All `needs` targets exist and the DAG is acyclic.
- [ ] Native matrices use `max-parallel: 2`; Docker matrices use `max-parallel: 1`, and top-level Docker jobs remain serialized.
- [ ] The endpoint choice and preflight contain exactly the approved dev, stage, and production URLs.
- [ ] `IR_API_KEY` is referenced only through GitHub secrets.
- [ ] All third-party action references are 40-character SHAs.
- [ ] The PSE action is followed by the readiness guard.
- [ ] Docker jobs use the pinned BAF frontend digest.
- [ ] Native workdirs are fixture-specific.
- [ ] Docker outer collection remains disabled.
- [ ] Locks are synchronized with manifests.
- [ ] Vulnerable packages are documented and OSV-checked.
- [ ] No exploit code or untrusted package install scripts were added.
- [ ] The original `qa-automation-prod` tracked tree remains unchanged.

After push:

- [ ] GitHub still recognizes the workflow by name.
- [ ] The complete run succeeds.
- [ ] Number of successful jobs equals preflight + mirror preparation + mirror consumer check + variations + summary.
- [ ] Every variation has successful `Start InvisiRisk BAF` and `Post Start InvisiRisk BAF` steps.
- [ ] Logs contain one `End signal sent successfully (HTTP 200)` per variation.
- [ ] Logs contain no `PSE setup failed` or finalization fatal pattern.
- [ ] The IR stage portal shows the expected build/jobs.

---

## 21. Troubleshooting map

| Symptom | Likely cause | Correct response |
|---|---|---|
| `Cannot find matching keyid` during pnpm setup | Old bundled Corepack key set | Keep exact global pnpm installation before PSE |
| `UnknownIssuer` from uv | uv is not using native CA store | Keep `--native-tls` |
| Composer refuses vulnerable Guzzle | Composer security blocking | Keep test-only `--no-security-blocking`; never use in production |
| `missing go.sum entry` | Manifest changed without checksum update | Regenerate/verify `go.sum` |
| `PSE_PROXY_IP: unbound variable` | PSE partially failed but action continued | Read earlier PSE logs; keep readiness guard |
| Public ECR `429 Too Many Requests` / `Data limit exceeded` | Each isolated Docker job is pulling the BAF frontend anonymously | Preserve `prepare-baf-frontend`, the digest-verified GHCR mirror, GHCR login steps, and serialized Docker chain |
| Bootstrap HTTP 502 or PSE readiness timeout | Selected IR environment overload or service issue | Confirm native concurrency is at most 2 and Docker concurrency is 1; retry only after checking service health |
| Stage policy fetch timeout or `/end` HTTP 000 | Stage host may be routed through PSE | Preserve stage host in both runtime NO_PROXY forms |
| GitHub says duplicate `no_proxy` | Case-insensitive environment keys | Define only uppercase globally; write lowercase at runtime |
| Python Docker import error | Historical package incompatible at runtime | Inspect installed metadata; do not execute vulnerable library code |
| Alpine finalization fails after build succeeds | PSE/BAF TLS or finalization issue | Inspect post-action log, not just Docker output |
| Summary fails | At least one upstream group did not succeed | Inspect the individual matrix cell; summary is behaving correctly |

---

## 22. Security invariants

These are non-negotiable unless the repository owner explicitly changes the test strategy:

1. **Private repository.**
2. **Approved endpoints only.** `IR_API_URL` must be one of the exact dev, stage, or production choices enforced by preflight.
3. **Secret only.** Never hardcode, echo, artifact, or document the API key.
4. **No mutable action references.** Pin exact SHAs.
5. **Pinned source BAF frontend digest and digest-verified authenticated GHCR mirror.**
6. **Minimal GitHub permissions.**
7. **No automatic untrusted pull-request execution with secrets.**
8. **Maximum two concurrent native PSE sessions and one Docker PSE/frontend job at a time.**
9. **Readiness validation after every PSE setup.**
10. **PSE's automatic post finalization remains enabled.**
11. **No exploit code.** Vulnerable versions are passive dependency fixtures.
12. **Install scripts disabled where supported.**
13. **No vulnerable library execution unless the scenario explicitly requires and safely isolates it.**
14. **No editing existing repositories as part of maintaining this suite.**

---

## 23. Known limitations

### IR backend assertions are not automated

The final run proves that:

- the workloads ran,
- the PSE setup completed,
- the PSE post action completed,
- and each `/end` signal returned HTTP 200.

It does **not** independently query IR to prove that every expected PURL, SBOM edge, vulnerability, or policy result exists. A supported read-only IR assertion API and stable run correlation mechanism are needed for that next step.

Until then, inspect the stage portal manually. Do not describe workload success alone as proof of correct vulnerability mapping.

### Node action runtime deprecation

GitHub warns that several pinned actions, including the current PSE action metadata, target Node 20 and are being forced onto Node 24. The run succeeds, but `invisirisk/pse-action` should update its action runtime declaration in its own repository. Do not edit that separate repository without explicit authorization.

### Base container images

The BAF frontend is digest-pinned, but most fixture base images use exact tags rather than immutable digests. A future hardening pass can pin each architecture-specific base digest, but must account for multi-architecture manifests.

### Ecosystem lock coverage

Not every ecosystem currently has a checked-in lockfile. Direct versions are exact, and the full cloud run validates resolution, but transitive package versions may move for fixtures without locks.

### Scope

This version covers GitHub Actions only. It now exercises Windows and macOS
runner canaries, but those new combinations remain unverified until the expanded
cloud run completes. It does not test non-GitHub CI providers, private
registries, or the complete BAF allow/block policy matrix.

---

## 24. Recommended next enhancement

The highest-value next capability is a read-only IR verifier that accepts the GitHub run ID plus stable job identifier and polls IR after PSE finalization.

For each variation it should assert:

- IR build exists.
- Correct job exists and has the terminal status.
- Expected package manager/source was observed.
- Exact direct vulnerable package/version appears.
- Required transitive dependency edges appear when applicable.
- Generated SBOM contains expected PURLs.
- Expected advisory maps to the fixture.
- Evidence timestamp belongs to the current run.
- No result from another fixture contaminated the job.

Only after these assertions exist should this suite be called full backend conformance rather than a BAF workload and ingestion suite.

---

## 25. Rules for the next AI agent

1. Work only in `invisirisk-baf-github-matrix` unless the user explicitly names another repository.
2. Never read, print, request, or move the value of `IR_API_KEY`.
3. Read the current workflow and git history before changing anything.
4. Preserve one manually triggered GitHub workflow unless the user explicitly changes that requirement.
5. Preserve the exact endpoint allowlist, centralized secret handling, and the PSE concurrency limit.
6. Treat PSE setup/post failure as a product/integration failure; do not hide it with `continue-on-error`.
7. Separate fixture failure from PSE failure by inspecting the failed step and post-action logs.
8. Do not claim IR vulnerability mapping succeeded solely because GitHub is green.
9. Regenerate locks whenever manifests change.
10. Verify historical vulnerable versions against a recognized advisory database before adding them.
11. Do not add a package just because it has a security-sounding name; avoid dependency-confusion and typosquatting risk.
12. Do not commit or push unless the user explicitly asks, even if local documentation or code is ready.

---

## 26. Final reference

- Repository: https://github.com/ir-bibekpradhan/invisirisk-baf-github-matrix
- Workflow: `.github/workflows/baf-full-matrix.yml`
- Human README: `README.md`
- Vulnerable fixture register: `fixtures/INTENTIONALLY-VULNERABLE.md`
- Final verified run: https://github.com/ir-bibekpradhan/invisirisk-baf-github-matrix/actions/runs/35048450608
- Final verified commit: `b46a2da0abe7fbd1f9fe82a510b0f8cf3499c23c`
