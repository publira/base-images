# Third-Party Notices

This image is an aggregate of independently licensed software. This file
identifies the directly installed tools, their source locations, and their
applicable licenses. It does not replace the notices included by Debian
packages under `/usr/share/doc/<package>/copyright` or by the upstream tools.

The Apache-2.0, BSD-3-Clause, and GPL-3.0 license texts are installed beside
this file. The MIT license text is also installed beside this file. The
copyright notices for the directly redistributed MIT-licensed tools follow.

- GitHub CLI: Copyright (c) 2019 GitHub Inc.
- Node.js: Copyright Node.js contributors.
- Rust: Copyright (c) The Rust Project Contributors
- pnpm: Copyright (c) 2015-2016 Rico Sta. Cruz and other contributors and
  Copyright (c) 2016-2026 Zoltan Kochan and other contributors
- actionlint: Copyright (c) 2021 rhysd

## Base image and operating-system packages

- `mcr.microsoft.com/devcontainers/base`, in the Trixie variant that
  `Dockerfile` pins, is built from
  [devcontainers/images](https://github.com/devcontainers/images) (MIT).
- Debian Trixie and the packages installed with `apt` are subject to their
  individual copyright and license notices under `/usr/share/doc`.

## Languages and frameworks

| Component | Version | License | Corresponding source |
| --- | --- | --- | --- |
| Go | 1.27.5 | BSD-3-Clause | <https://github.com/golang/go/tree/go1.27.5> | <!-- renovate: datasource=golang-version depName=go -->
| Flutter | 3.50.4 | BSD-3-Clause | <https://github.com/flutter/flutter/tree/3.50.4> | <!-- renovate: datasource=flutter-version depName=flutter -->
| Node.js | 26.15.1 | MIT and third-party notices | <https://github.com/nodejs/node/tree/v26.15.1> | <!-- renovate: datasource=node-version depName=node -->
| Rust | 1.101.0 | MIT OR Apache-2.0 and third-party notices | <https://github.com/rust-lang/rust/tree/1.101.0> | <!-- renovate: datasource=rust-version depName=rust -->

## Command-line tools

| Component | Version | License | Corresponding source |
| --- | --- | --- | --- |
| golangci-lint | 2.16.0 | GPL-3.0-only | <https://github.com/golangci/golangci-lint/tree/v2.16.0> | <!-- renovate: datasource=github-releases depName=golangci/golangci-lint versioning=semver-coerced -->
| ShellCheck | 0.12.0 | GPL-3.0-or-later | <https://github.com/koalaman/shellcheck/tree/v0.12.0> | <!-- renovate: datasource=github-releases depName=koalaman/shellcheck versioning=semver-coerced -->
| shfmt | 3.15.0 | BSD-3-Clause | <https://github.com/mvdan/sh/tree/v3.15.0> | <!-- renovate: datasource=github-releases depName=mvdan/sh versioning=semver-coerced -->
| actionlint | 1.7.12 | MIT | <https://github.com/rhysd/actionlint/tree/v1.7.12> | <!-- renovate: datasource=github-releases depName=rhysd/actionlint versioning=semver-coerced -->
| AWS CLI | 2.44.11 | Apache-2.0 and third-party notices | <https://github.com/aws/aws-cli/tree/2.44.11> | <!-- renovate: datasource=github-tags depName=aws/aws-cli versioning=semver-coerced -->
| Google Cloud CLI | 596.0.2 | Apache-2.0 and third-party notices | <https://storage.googleapis.com/cloud-sdk-release/google-cloud-cli-596.0.2-linux-arm.tar.gz> | <!-- renovate: datasource=custom.google-cloud-cli depName=google-cloud-cli -->
| GitHub CLI | 2.108.0 | MIT | <https://github.com/cli/cli/tree/v2.108.0> | <!-- renovate: datasource=github-releases depName=cli/cli versioning=semver-coerced -->
| pnpm | 12.31.0 | MIT | <https://github.com/pnpm/pnpm/tree/v12.31.0> | <!-- renovate: datasource=npm depName=pnpm -->

## AI agent CLIs

| Component | Version | License | Corresponding source |
| --- | --- | --- | --- |
| Codex | 0.180.0 | Apache-2.0 and third-party notices | <https://github.com/openai/codex/tree/rust-v0.180.0> | <!-- renovate: datasource=npm depName=@openai/codex -->
| Grok Build | 1.0.121 | Apache-2.0 and third-party notices | <https://github.com/xai-org/grok-build> | <!-- renovate: datasource=npm depName=@xai-official/grok -->

`golangci-lint` and ShellCheck are distributed as unmodified, separate GPL-3.0
programs. Their exact Corresponding Source is available at the versioned URLs
above at no charge. A copy of that source is also published beside the image as
`ghcr.io/publira/base-images/publira-dev-corresponding-source`, tagged exactly
like the image version it belongs to, so it remains available on equivalent
terms for as long as that image version is offered.

The Rust entry covers `rustc`, the standard library, Cargo, rustfmt, and
Clippy, installed unmodified from one official release. Their license texts and
the notices of the third-party code linked into them are kept under `rust`,
`cargo`, `rustfmt`, and `clippy` in `/usr/local/share/doc`. That code includes
crates under MPL-2.0. Their source, like that of every other bundled crate, is
in the `rustc-<version>-src.tar.xz` archive of the same release at
<https://static.rust-lang.org/dist/>.

The Google Cloud CLI has no public source repository. Its Python source ships
in Google's versioned release archive, linked above. The Python source is the
same in the archive for each architecture; only the prebuilt helpers differ.
The license files of its bundled third-party code are kept under
`~/.local/share/tool-install/gcloud/current/google-cloud-sdk`.
The image removes the Python interpreter bundled
in the x86_64 archive and runs the CLI on Debian's `python3` instead.
