# Publira base images

Prebuilt development images shared by Publira repositories. GitHub Actions
publishes `ghcr.io/publira/base-images/publira-dev:latest`.

This project is licensed under the [Apache License 2.0](LICENSE).

## Contents

- Go development environment with golangci-lint, Flutter SDK, and PostgreSQL and
  Valkey clients
- Rust toolchain with rustc, Cargo, rustfmt, and Clippy, and clang, CMake,
  Ninja, and pkg-config for native builds
- ShellCheck and shfmt for shell scripts
- actionlint for GitHub Actions workflows
- Node.js with a preinstalled pnpm, AWS CLI, Google Cloud CLI, GitHub CLI,
  Codex, and Grok Build

Use the image as the Dev Container `image`.

CLIs that belong to one project, such as code generators, migration tools, and
scanners, are not included. Pin them in that project's `package.json` as pnpm
`gh-release:` dependencies, so that its Dev Container and CI run the same
version.

## Rust

The image installs one pinned stable release from the official distribution
instead of rustup, so building a project never starts with a toolchain
download. A `rust-toolchain.toml` file and the `cargo +<toolchain>` syntax are
rustup features and have no effect here. Declare the minimum supported version
as `rust-version` in `Cargo.toml` instead. Cargo keeps its caches in
`~/.cargo`, which the container user can write.

## Installing CLI tools

Run `tool-install` as the container user to install or replace a command.
Omit the version or use `@latest` for the latest stable release. An exact
version also works for downgrades. Repeating the same version skips installation.

```sh
tool-install codex
tool-install grok@latest
tool-install aws@2.44.5
```

The image uses the same installer for `golangci-lint`, `shellcheck`, `shfmt`,
`actionlint`, `aws`, `gcloud`, `gh`, `pnpm`, `codex`, and `grok`.
Commands live in `~/.local/bin`. Multi-file installations use
`${XDG_DATA_HOME:-$HOME/.local/share}/tool-install`. pnpm still honors the
project packageManager field. Published notices and attestations describe
the versions built into the image before any local changes.

## Claude Code

Claude Code is deliberately not included. Anthropic distributes it under
commercial terms and does not provide an express permission to redistribute
the CLI in this public image. Run `tool-install claude` inside a running
container to use Anthropic’s native installer.

## Third-party software

License notices and source locations are available in
[`dev/THIRD_PARTY_NOTICES.md`](dev/THIRD_PARTY_NOTICES.md) and are included in
the image at `/usr/local/share/licenses/publira-base-images/`. They are checked
against [`dev/third-party.json`](dev/third-party.json), which records the build
argument, license, and upstream source location of every redistributed tool.

The tables in that file are generated rather than authored:
`./scripts/check-third-party-notices.sh --write` renders them from the manifest
and the build arguments in the Dockerfile. A version bump does not need it:
every row ends with the Renovate annotation of its build argument, in an HTML
comment that renders as nothing, so the custom manager in
[`.github/renovate.json5`](.github/renovate.json5) lets Renovate rewrite the
version column and the tag in the source URL in the same pull request that
moves the build argument. The prose around the tables — the copyright notices,
the base image, and the GPL-3.0 paragraph — stays hand-written.

The Corresponding Source of the redistributed GPL-3.0 components is published
beside each image and shares its tags, so it stays available for as long as the
matching image:

```sh
oras pull ghcr.io/publira/base-images/publira-dev-corresponding-source:latest
```

## Supply chain

Each published image carries a SLSA provenance attestation and an SPDX SBOM per
platform, and the publishing workflow fails if either is missing from the
manifest it just pushed:

```sh
docker buildx imagetools inspect \
  --format '{{ json .SBOM }}' \
  ghcr.io/publira/base-images/publira-dev:latest
```

The published manifest is additionally attested by GitHub, which binds it to
the workflow run that produced it:

```sh
gh attestation verify \
  oci://ghcr.io/publira/base-images/publira-dev:latest \
  --repo publira/base-images
```

Every pull request runs [`.github/workflows/verify.yml`](.github/workflows/verify.yml),
which checks the metadata those guarantees depend on:

- [`scripts/check-renovate-coverage.sh`](scripts/check-renovate-coverage.sh)
  confirms that every version argument carries a Renovate annotation, that base
  images are pinned by digest, that workflow actions are pinned to a commit, and
  that every notices row carries the annotation that keeps it in step.
- [`scripts/check-third-party-notices.sh`](scripts/check-third-party-notices.sh)
  confirms that the notices describe exactly the tools and versions the image
  installs, that the license texts ship inside the image, and that every
  documented source location still exists upstream. With `--write` it
  regenerates the tables first, so the comparison only reports mistakes that
  are not derived data.
- [`scripts/collect-corresponding-source.sh`](scripts/collect-corresponding-source.sh)
  downloads the Corresponding Source archives that the publishing workflow
  stores next to the image.

## Publishing

Pushing changes to `dev/`, `scripts/`, or the publishing workflow on `main`
publishes the `latest` tag to GitHub Container Registry. A weekly scheduled run
rebuilds and republishes every image without the layer cache, so images keep
picking up operating-system and upstream tool updates even when this repository
has no source change. The same cache-free rebuild can be requested manually
when running the workflow. After the first publication, configure the package
visibility so that Publira repositories can pull it.

To validate the image locally, run:

```sh
docker build --tag publira-base-images:test dev
```

Versions are declared as Dockerfile build arguments and maintained by Renovate.

## Development

This repository includes a lightweight Dev Container based on the standard
`devcontainers/base` Trixie image. It adds Docker-in-Docker without Moby so
contributors can build and test the images locally. The inner Docker daemon
caps its build cache at 20 GB, and each start removes images older than a week
that no container uses, so repeated image builds do not fill the host disk.
