# Intentionally vulnerable dependency fixtures

> **Warning:** This repository deliberately installs historical package versions with published security advisories. It is for isolated InvisiRisk BAF testing only. Do not copy these manifests into production applications. No exploit code is included, and package lifecycle scripts are disabled where supported.

Candidate versions were checked against the [OSV vulnerability database](https://osv.dev) on **2026-09-16**. Counts can increase as advisories are added or aliases are merged.

| Ecosystem | Package and exact version | OSV records when checked | Example advisory | Used by |
|---|---:|---:|---|---|
| npm | `lodash@4.17.11` | 7 | `GHSA-35jh-r3h4-6jhm` | npm, pnpm, Yarn, Bun, Deno and Docker-action fixtures |
| npm | `minimist@0.0.8` | 2 | `GHSA-vh95-rmgr-6w4m` | npm, pnpm, Yarn, Bun and Deno fixtures |
| npm | `jquery@3.4.1` | 2 | `GHSA-gxr4-xjj5-5px2` | npm, pnpm, Yarn, Bun and Deno fixtures |
| npm | `node-fetch@2.6.0` | 2 | `GHSA-r683-j2x4-v87g` | npm, pnpm, Yarn, Bun, Deno and Docker-action fixtures |
| PyPI | `requests==2.19.1` | 10 | `GHSA-9wx4-h78v-vm56` | pip, Poetry and uv fixtures |
| PyPI | `urllib3==1.23` | 22 | `GHSA-34jh-p97f-mpxf` | pip, Poetry and uv fixtures |
| PyPI | `Jinja2==2.11.2` | 10 | `GHSA-cpwx-vrp4-4pq7` | pip, Poetry and uv fixtures |
| PyPI | `Werkzeug==0.16.1` | 16 | `GHSA-29vq-49wr-vm6x` | pip, Poetry and uv fixtures |
| RubyGems | `rack 2.2.3` | 32 | `GHSA-22f2-v57c-j9cx` | Bundler fixture |
| RubyGems | `sinatra 2.0.8.1` | 4 | `GHSA-2x8x-jmrp-phxw` | Bundler fixture |
| RubyGems | `webrick 1.7.0` | 2 | `GHSA-6f62-3596-g6w7` | Bundler fixture |
| Maven | `log4j-core:2.14.1` | 7 | `GHSA-jfh8-c2jp-5v3q` / Log4Shell family | Maven and Gradle fixtures |
| Maven | `commons-collections:3.2.1` | 2 | `GHSA-6hgm-866r-3cjv` | Maven and Gradle fixtures |
| Maven | `jackson-databind:2.9.8` | 55 | `GHSA-27xj-rqx5-2255` | Maven and Gradle fixtures |
| Maven | `commons-fileupload:1.3.3` | 2 | `GHSA-hfrx-6qgj-fp6c` | Maven and Gradle fixtures |
| NuGet | `Newtonsoft.Json 12.0.1` | 1 | `GHSA-5crp-9r3c-p9vr` | NuGet fixture |
| NuGet | `RestSharp 106.11.7` | 1 | `GHSA-9pq7-rcxv-47vq` | NuGet fixture |
| NuGet | `System.Text.Encodings.Web 4.7.1` | 1 | `GHSA-ghhp-997w-qr28` | NuGet fixture |
| Go | `golang.org/x/net v0.7.0` | 23 | `GHSA-4v7x-pqxf-cx7m` | Go modules fixture |
| Go | `github.com/dgrijalva/jwt-go v3.2.0+incompatible` | 2 | `GO-2020-0017` | Go modules fixture |
| Go | `golang.org/x/text v0.3.7` | 3 | `GO-2022-1059` | Go modules fixture |
| crates.io | `time 0.1.44` | 2 | `RUSTSEC-2020-0071` | Cargo fixture |
| crates.io | `chrono 0.4.19` | 1 | `RUSTSEC-2020-0159` | Cargo fixture |
| crates.io | `smallvec 0.6.13` | 2 | `RUSTSEC-2021-0003` | Cargo fixture |
| Packagist | `guzzlehttp/guzzle 7.9.2` | 9 | `GHSA-94pj-82f3-465w` | Composer fixture |
| Packagist | `firebase/php-jwt 5.2.0` | 2 | `GHSA-2x45-7fc3-mxwq` | Composer fixture |
| Packagist | `symfony/http-foundation 5.4.20` | 2 | `GHSA-3rg7-wf37-54rm` | Composer fixture |

## Test expectations

For every applicable matrix job:

1. The package installation itself should complete.
2. BAF should record the exact package and version.
3. IR should generate the corresponding dependency/SBOM entry.
4. IR vulnerability mapping should associate the published advisory after ingestion completes.
5. The original package version must remain unchanged so the fixture stays reproducible.

Composer's current security-blocking default is explicitly bypassed only in this test workflow with `--no-security-blocking`, allowing BAF and IR to observe the known-vulnerable package. This is never appropriate for a production build.
