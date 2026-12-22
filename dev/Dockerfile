FROM mcr.microsoft.com/devcontainers/base:2.2.7-trixie@sha256:41ff7ce12ec45f2704f27a6e091831186ad922ec8112e6339425bfefdf5a70f9

# Foundational languages and frameworks
# renovate: datasource=golang-version depName=go
ARG GO_VERSION=1.27.5
# renovate: datasource=flutter-version depName=flutter
ARG FLUTTER_VERSION=3.50.4
# renovate: datasource=node-version depName=node
ARG NODE_VERSION=26.15.1

# CLI tools
# renovate: datasource=github-releases depName=go-task/task versioning=semver-coerced
ARG TASK_VERSION=3.55.0
# renovate: datasource=github-releases depName=sqlc-dev/sqlc versioning=semver-coerced
ARG SQLC_VERSION=1.31.1
# renovate: datasource=github-releases depName=bufbuild/buf versioning=semver-coerced
ARG BUF_VERSION=1.76.0
# renovate: datasource=github-releases depName=golang-migrate/migrate versioning=semver-coerced
ARG MIGRATE_VERSION=4.20.1
# renovate: datasource=github-releases depName=golangci/golangci-lint versioning=semver-coerced
ARG GOLANGCI_LINT_VERSION=2.16.0
# renovate: datasource=github-releases depName=koalaman/shellcheck versioning=semver-coerced
ARG SHELLCHECK_VERSION=0.12.0
# renovate: datasource=github-releases depName=mvdan/sh versioning=semver-coerced
ARG SHFMT_VERSION=3.15.0
# renovate: datasource=github-releases depName=rhysd/actionlint versioning=semver-coerced
ARG ACTIONLINT_VERSION=1.7.12
# renovate: datasource=github-releases depName=wait4x/wait4x versioning=semver-coerced
ARG WAIT4X_VERSION=3.7.3
# renovate: datasource=github-releases depName=aquasecurity/trivy versioning=semver-coerced
ARG TRIVY_VERSION=0.77.0
# renovate: datasource=github-releases depName=google/osv-scanner versioning=semver-coerced
ARG OSV_SCANNER_VERSION=2.8.0
# renovate: datasource=github-tags depName=aws/aws-cli versioning=semver-coerced
ARG AWS_CLI_VERSION=2.44.6
# renovate: datasource=custom.google-cloud-cli depName=google-cloud-cli
ARG GCLOUD_VERSION=596.0.1
# renovate: datasource=github-releases depName=cli/cli versioning=semver-coerced
ARG GITHUB_CLI_VERSION=2.108.0
# renovate: datasource=npm depName=pnpm
ARG PNPM_VERSION=12.30.1

# AI agent CLIs
# renovate: datasource=npm depName=@openai/codex
ARG CODEX_VERSION=0.179.0
# renovate: datasource=npm depName=@xai-official/grok
ARG GROK_VERSION=1.0.116

# libvips-dev brings libheif with its decoder plugins only. The aomenc plugin
# lets libvips encode AVIF, which publira server's image delivery serves to
# every current browser, as the production publira image does.
RUN apt-get update && export DEBIAN_FRONTEND=noninteractive \
 && apt-get -y install --no-install-recommends postgresql-client valkey-tools \
    clang cmake ninja-build pkg-config libgtk-3-dev libvips-dev \
    libheif-plugin-aomenc unzip xz-utils python3 jq

RUN set -eux; \
  arch="$(dpkg --print-architecture)"; \
  case "$arch" in \
    amd64) go_arch="amd64" ;; \
    arm64) go_arch="arm64" ;; \
    *) echo "Unsupported architecture: $arch"; exit 1 ;; \
  esac; \
  curl -fsSL "https://go.dev/dl/go${GO_VERSION}.linux-${go_arch}.tar.gz" \
    | tar -xz -C /usr/local; \
  ln -sf /usr/local/go/bin/go /usr/local/bin/go; \
  ln -sf /usr/local/go/bin/gofmt /usr/local/bin/gofmt

# Install Flutter from its version tag rather than the x64-only SDK archive.
# The Flutter tool downloads the architecture-specific Dart SDK when precached.
ENV FLUTTER_HOME=/usr/local/flutter
ENV PATH="/usr/local/go/bin:${FLUTTER_HOME}/bin:${PATH}"
RUN git clone --depth 1 --branch "${FLUTTER_VERSION}" https://github.com/flutter/flutter.git "${FLUTTER_HOME}" \
 && git -C "${FLUTTER_HOME}" switch -c stable

RUN set -eux; \
  arch="$(dpkg --print-architecture)"; \
  case "$arch" in \
    amd64) node_arch="x64" ;; \
    arm64) node_arch="arm64" ;; \
    *) echo "Unsupported architecture: $arch"; exit 1 ;; \
  esac; \
  curl -fsSL "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-${node_arch}.tar.xz" \
    | tar -xJ --strip-components=1 -C /usr/local; \
  node --version; \
  go version

RUN flutter precache \
 && flutter --disable-analytics \
 && dart --disable-analytics \
 && chown -R vscode:vscode "${FLUTTER_HOME}" \
 && ln -sf "${FLUTTER_HOME}/bin/flutter" /usr/local/bin/flutter \
 && ln -sf "${FLUTTER_HOME}/bin/dart" /usr/local/bin/dart

RUN install -d -m 0755 /usr/local/share/licenses/publira-base-images \
 && install -m 0644 /usr/share/common-licenses/Apache-2.0 \
    /usr/local/share/licenses/publira-base-images/Apache-2.0.txt \
 && install -m 0644 /usr/share/common-licenses/BSD \
    /usr/local/share/licenses/publira-base-images/BSD-3-Clause.txt \
 && install -m 0644 /usr/share/common-licenses/GPL-3 \
    /usr/local/share/licenses/publira-base-images/GPL-3.0.txt

COPY THIRD_PARTY_NOTICES.md /usr/local/share/licenses/publira-base-images/THIRD_PARTY_NOTICES.md
COPY licenses/MIT.txt /usr/local/share/licenses/publira-base-images/MIT.txt

COPY --chmod=0755 tool-install.sh /usr/local/bin/tool-install

USER vscode
ENV CLOUDSDK_PYTHON=/usr/bin/python3
ENV PNPM_HOME=/home/vscode/.local/share/pnpm
ENV PATH="/home/vscode/.local/bin:${PATH}"

RUN tool-install "task@${TASK_VERSION}" \
 && tool-install "sqlc@${SQLC_VERSION}" \
 && tool-install "buf@${BUF_VERSION}" \
 && tool-install "migrate@${MIGRATE_VERSION}" \
 && tool-install "golangci-lint@${GOLANGCI_LINT_VERSION}" \
 && tool-install "shellcheck@${SHELLCHECK_VERSION}" \
 && tool-install "shfmt@${SHFMT_VERSION}" \
 && tool-install "actionlint@${ACTIONLINT_VERSION}" \
 && tool-install "wait4x@${WAIT4X_VERSION}" \
 && tool-install "trivy@${TRIVY_VERSION}" \
 && tool-install "osv-scanner@${OSV_SCANNER_VERSION}"

RUN tool-install "aws@${AWS_CLI_VERSION}" \
 && tool-install "gh@${GITHUB_CLI_VERSION}" \
 && tool-install "gcloud@${GCLOUD_VERSION}" \
 && test "$(gcloud config get core/disable_usage_reporting 2>/dev/null)" = "True" \
 && gsutil version && bq version

RUN tool-install "pnpm@${PNPM_VERSION}" \
 && tool-install "codex@${CODEX_VERSION}" \
 && tool-install "grok@${GROK_VERSION}"
