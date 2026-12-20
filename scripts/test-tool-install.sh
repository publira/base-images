#!/usr/bin/env bash
# Run inside the development image, without network access.
set -euo pipefail

test "$(id -un)" = vscode
test "$(stat -c %u /usr/local/bin/tool-install)" = 0
test ! -w /usr/local/bin/tool-install
! command -v claude || exit 1
for name in task sqlc buf migrate golangci-lint shellcheck shfmt actionlint wait4x trivy osv-scanner aws gh gcloud pnpm codex grok gsutil bq pnpx aws_completer; do
  test "$(command -v "$name")" = "$HOME/.local/bin/$name"
  test -w "$HOME/.local/bin/$name"
done
bash -lic 'test "$(command -v task)" = "$HOME/.local/bin/task"'
test -z "$(find "$HOME/.local/share/tool-install" ! -writable -print -quit)"
sudo -n sh -c 'case "$PATH" in */home/vscode/*) exit 1 ;; esac'

# A repeat must work offline. Neither an invalid input nor an unavailable
# replacement may disturb the executable.
version=$(shfmt --version)
tool-install "shfmt@${version#v}"
if tool-install shfmt@bad || tool-install shfmt@999999.0.0; then exit 1; fi
test "$(shfmt --version)" = "$version"
