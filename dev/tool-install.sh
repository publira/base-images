#!/usr/bin/env bash
set -euo pipefail

fail() {
  echo "tool-install: $*" >&2
  exit 1
}

[[ $# == 1 ]] || fail "usage: tool-install NAME[@VERSION]"
tool=${1%%@*}
version=latest
if [[ $1 == *@* ]]; then version=${1#*@}; fi
stable='^[0-9]+\.[0-9]+\.[0-9]+$'
[[ $version == latest || $version =~ $stable ]] || fail "expected latest or X.Y.Z"

arch=$(dpkg --print-architecture)
case "$arch" in
  amd64)
    machine=x86_64
    trivy=64bit
    sdk=x86_64
    ;;
  arm64)
    machine=aarch64
    trivy=ARM64
    sdk=arm
    ;;
  *) fail "unsupported architecture $arch" ;;
esac

fetch() {
  curl -fsSL --retry 2 "$@" || fail "cannot download $tool@$version from $1"
}

release() {
  repo=https://github.com/$1/releases
  if [[ $version == latest ]]; then
    local url
    url=$(fetch "$repo/latest" -o /dev/null -w '%{url_effective}')
    version=${url##*/v}
  fi
}

npm_latest() {
  if [[ $version == latest ]]; then
    version=$(fetch "https://registry.npmjs.org/$1/latest" | jq -er .version)
  fi
}

flag=--version
case "$tool" in
  task) release go-task/task ;;
  sqlc)
    release sqlc-dev/sqlc
    flag=version
    ;;
  buf) release bufbuild/buf ;;
  migrate)
    release golang-migrate/migrate
    flag=-version
    ;;
  golangci-lint)
    release golangci/golangci-lint
    flag=version
    ;;
  shellcheck) release koalaman/shellcheck ;;
  shfmt) release mvdan/sh ;;
  actionlint) release rhysd/actionlint ;;
  wait4x)
    release wait4x/wait4x
    flag=version
    ;;
  trivy) release aquasecurity/trivy ;;
  osv-scanner) release google/osv-scanner ;;
  gh) release cli/cli ;;
  aws)
    if [[ $version == latest ]]; then
      version=$(fetch https://api.github.com/repos/aws/aws-cli/tags | jq -er '[.[].name | select(startswith("2."))][0]')
    fi
    ;;
  gcloud)
    if [[ $version == latest ]]; then
      version=$(fetch https://dl.google.com/dl/cloudsdk/channels/rapid/components-2.json | jq -er .version)
    fi
    flag=version
    ;;
  pnpm) npm_latest pnpm ;;
  codex) npm_latest @openai/codex ;;
  grok) npm_latest @xai-official/grok ;;
  claude) npm_latest @anthropic-ai/claude-code ;;
  *) fail "unknown tool '$tool'" ;;
esac
[[ $version =~ $stable ]] || fail "could not resolve a stable release for $tool"

bin=$HOME/.local/bin
data=${XDG_DATA_HOME:-$HOME/.local/share}
mkdir -p "$bin" "$data"
# Keep project-specific pnpm version selection out of both probes.
cd /
matches() {
  local output
  output=$("$1" "$flag" 2>&1) || {
    echo "$output" >&2; return 1
  }
  [[ $output =~ (^|[^0-9.])([0-9]+\.[0-9]+\.[0-9]+)($|[^0-9.a-zA-Z-]) && ${BASH_REMATCH[2]} == "$version" ]]
}
if [[ -x $bin/$tool ]] && matches "$bin/$tool"; then
  echo "$tool@$version already installed"
  exit 0
fi

work=$(mktemp -d)
payload=
cleanup() {
  rm -rf "$work"
  if [[ -n $payload ]]; then rm -rf "$payload"; fi
}
trap cleanup EXIT
cd "$work"
trap 'echo "tool-install: failed to install $tool@$version" >&2' ERR
base=${repo:-}/download/v$version

asset() {
  fetch "$base/$1" -o "$1"
  if [[ -n ${2:-} ]]; then
    fetch "$base/$2" -o checksums
    awk -v file="$1" '$2 == file {print $1 "  " file}' checksums | sha256sum -c -
  fi
}

archive() {
  asset "$1" "${3:-}"
  tar xf "$1" "$2"
  candidate=$work/$2
}

case "$tool" in
  task)
    fetch https://taskfile.dev/install.sh -o install.sh
    sh install.sh -b "$work" "v$version"
    candidate=$work/task
    ;;
  sqlc) archive "sqlc_${version}_linux_$arch.tar.gz" sqlc ;;
  buf) archive "buf-Linux-$machine.tar.gz" buf/bin/buf ;;
  migrate) archive "migrate.linux-$arch.tar.gz" migrate ;;
  golangci-lint)
    dir=golangci-lint-$version-linux-$arch
    archive "$dir.tar.gz" "$dir/golangci-lint"
    ;;
  shellcheck) archive "shellcheck-v$version.linux.$machine.tar.xz" "shellcheck-v$version/shellcheck" ;;
  shfmt)
    fetch "$base/shfmt_v${version}_linux_$arch" -o shfmt
    candidate=$work/shfmt
    ;;
  actionlint) archive "actionlint_${version}_linux_$arch.tar.gz" actionlint "actionlint_${version}_checksums.txt" ;;
  wait4x) archive "wait4x-linux-$arch.tar.gz" wait4x "wait4x-linux-$arch.tar.gz.sha256sum" ;;
  trivy) archive "trivy_${version}_Linux-$trivy.tar.gz" trivy "trivy_${version}_checksums.txt" ;;
  osv-scanner)
    file=osv-scanner_linux_$arch
    asset "$file" osv-scanner_SHA256SUMS
    candidate=$work/$file
    ;;
  gh)
    dir=gh_${version}_linux_$arch
    archive "$dir.tar.gz" "$dir/bin/gh"
    ;;
  *)
    # Native installers can create absolute symlinks. Keep their final paths
    # stable and isolate their configuration from the user's credentials.
    root=$data/tool-install/$tool
    mkdir -p "$root"
    payload=$(mktemp -d "$root/release.XXXXXXXX")
    mkdir "$payload/bin"
    commands=("$tool")
    export HOME=$payload XDG_DATA_HOME=$payload/share XDG_CONFIG_HOME=$payload/config
    case "$tool" in
      aws)
        fetch "https://awscli.amazonaws.com/awscli-exe-linux-$machine-$version.zip" -o aws.zip
        unzip -q aws.zip
        ./aws/install -i "$payload/cli" -b "$payload/bin"
        commands+=(aws_completer)
        ;;
      gcloud)
        fetch "https://storage.googleapis.com/cloud-sdk-release/google-cloud-cli-$version-linux-$sdk.tar.gz" -o sdk.tar.gz
        tar xf sdk.tar.gz -C "$payload"
        dir=$payload/google-cloud-sdk
        # The bundled interpreter links AGPL Berkeley DB. Use Debian Python.
        rm -rf "$dir/platform/bundledpythonunix" "$dir"/.install/bundled-python3-unix*
        config=$dir/lib/googlecloudsdk/core/config.json
        sed -i 's/"disable_updater": false/"disable_updater": true/' "$config"
        grep -qF '"disable_updater": true' "$config"
        printf '\n[component_manager]\ndisable_update_check = True\n' >>"$dir/properties"
        ln -s "$dir"/bin/{gcloud,gsutil,bq} "$payload/bin/"
        commands+=(gsutil bq)
        ;;
      pnpm)
        fetch https://get.pnpm.io/install.sh -o install.sh
        PNPM_VERSION=$version PNPM_HOME=$payload SHELL=/bin/sh ENV=$work/shrc sh install.sh
        if [[ ! -x $payload/bin/pnpm ]]; then
          ln -s "$payload"/{pnpm,pnpx} "$payload/bin/"
        fi
        commands+=(pnpx)
        for alias in pn pnx; do
          if [[ -x $payload/bin/$alias ]]; then commands+=("$alias"); fi
        done
        ;;
      codex)
        fetch https://chatgpt.com/codex/install.sh -o install.sh
        CODEX_HOME=$payload/codex CODEX_INSTALL_DIR=$payload/bin CODEX_NON_INTERACTIVE=true CODEX_RELEASE=$version sh install.sh
        ;;
      grok)
        fetch https://x.ai/cli/install.sh -o install.sh
        GROK_BIN_DIR=$payload/bin bash install.sh "$version"
        for alias in agent gork; do
          if [[ -x $payload/bin/$alias && (! -e $bin/$alias || $(readlink "$bin/$alias") == "$root/current/bin/$alias") ]]; then commands+=("$alias"); fi
        done
        ;;
      claude)
        fetch https://claude.ai/install.sh -o install.sh
        bash install.sh "$version"
        ln -s "$HOME/.local/bin/claude" "$payload/bin/claude"
        ;;
    esac
    # Some vendor libraries ship with read-only permissions.
    chmod -R u+w "$payload"
    for name in "${commands[@]}"; do test -x "$payload/bin/$name"; done
    candidate=$payload/bin/$tool
    ;;
esac

chmod u+wx "$candidate"
matches "$candidate" || fail "downloaded $tool did not report version $version"
if [[ -z $payload ]]; then
  temp=$(mktemp "$bin/.$tool.XXXXXXXX")
  install -m 0755 "$candidate" "$temp"
  mv -Tf "$temp" "$bin/$tool"
else
  old=$(readlink "$root/current" || true)
  ln -s "$payload" "$payload/next"
  mv -Tf "$payload/next" "$root/current"
  payload=
  for name in "${commands[@]}"; do
    ln -sfnT "$root/current/bin/$name" "$bin/$name"
  done
  if [[ $old == "$root"/release.???????? ]]; then rm -rf "$old"; fi
fi
echo "Installed $tool@$version"
