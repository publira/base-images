#!/usr/bin/env bash
# Run inside the development image, without network access.
set -euo pipefail

test "$(id -un)" = vscode
test "$(stat -c %u /usr/local/bin/tool-install)" = 0
test ! -w /usr/local/bin/tool-install
! command -v claude || exit 1
for name in golangci-lint actionlint aws gh gcloud pnpm codex grok gsutil bq pnpx aws_completer; do
  test "$(command -v "$name")" = "$HOME/.local/bin/$name"
  test -w "$HOME/.local/bin/$name"
done
# Project-specific CLIs belong to the consumers, not to the image.
for name in task sqlc buf migrate shellcheck shfmt wait4x trivy osv-scanner; do
  if command -v "$name"; then exit 1; fi
done
bash -lic 'test "$(command -v golangci-lint)" = "$HOME/.local/bin/golangci-lint"'
test -z "$(find "$HOME/.local/share/tool-install" ! -writable -print -quit)"
sudo -n sh -c 'case "$PATH" in */home/vscode/*) exit 1 ;; esac'

# A repeat must work offline. Neither an invalid input nor an unavailable
# replacement may disturb the executable.
version=$(golangci-lint version --short)
tool-install "golangci-lint@$version"
if tool-install golangci-lint@bad || tool-install golangci-lint@999999.0.0; then exit 1; fi
test "$(golangci-lint version --short)" = "$version"
