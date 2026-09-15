# Intentionally vulnerable dependency fixtures

> **Warning:** This repository deliberately installs historical package versions with published security advisories. It is for isolated InvisiRisk BAF testing only. Do not copy these manifests into production applications. No exploit code is included, and package lifecycle scripts are disabled where supported.

Candidate versions were checked against the [OSV vulnerability database](https://osv.dev) on **2026-09-15**. Counts can increase as advisories are added or aliases are merged.

| Ecosystem | Package and exact version | OSV records when checked | Example advisory | Used by |
|---|---:|---:|---|---|
| npm | `lodash@4.17.11` | 7 | `GHSA-35jh-r3h4-6jhm` | npm, pnpm, Yarn, Bun and Deno fixtures |
| npm | `minimist@0.0.8` | 2 | `GHSA-vh95-rmgr-6w4m` | npm, pnpm, Yarn, Bun and Deno fixtures |
| PyPI | `requests==2.19.1` | 10 | `GHSA-9wx4-h78v-vm56` | pip, Poetry and uv fixtures |
| PyPI | `urllib3==1.23` | 22 | `GHSA-34jh-p97f-mpxf` | pip, Poetry and uv fixtures |
| RubyGems | `rack 2.2.3` | 32 | `GHSA-22f2-v57c-j9cx` | Bundler fixture |
| Maven | `log4j-core:2.14.1` | 7 | `GHSA-jfh8-c2jp-5v3q` / Log4Shell family | Maven and Gradle fixtures |
| Maven | `commons-collections:3.2.1` | 2 | `GHSA-6hgm-866r-3cjv` | Maven and Gradle fixtures |
| NuGet | `Newtonsoft.Json 12.0.1` | 1 | `GHSA-5crp-9r3c-p9vr` | NuGet fixture |
| Go | `golang.org/x/net v0.7.0` | 23 | `GHSA-4v7x-pqxf-cx7m` | Go modules fixture |
| crates.io | `time 0.1.44` | 2 | `RUSTSEC-2020-0071` | Cargo fixture |
| Packagist | `guzzlehttp/guzzle 7.9.2` | 9 | `GHSA-94pj-82f3-465w` | Composer fixture |

## Test expectations

For every applicable matrix job:

1. The package installation itself should complete.
2. BAF should record the exact package and version.
3. IR should generate the corresponding dependency/SBOM entry.
4. IR vulnerability mapping should associate the published advisory after ingestion completes.
5. The original package version must remain unchanged so the fixture stays reproducible.

Composer's current security-blocking default is explicitly bypassed only in this test workflow with `--no-security-blocking`, allowing BAF and IR to observe the known-vulnerable package. This is never appropriate for a production build.
