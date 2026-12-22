#!/usr/bin/env bash
# Run inside the development image, without network access. The only argument
# is the Rust version the Dockerfile pins.
set -euo pipefail

rust_version="${1:?the pinned Rust version is required}"

test "$(id -un)" = vscode
if command -v rustup; then exit 1; fi

# Every component must come from the pinned release. rustfmt and Clippy carry
# version numbers of their own, so the commit they were built from is compared.
[[ "$(rustc --version)" = "rustc ${rust_version} "* ]]
[[ "$(cargo --version)" = "cargo ${rust_version} "* ]]
commit="$(rustc --version --verbose | sed -n 's/^commit-hash: //p')"
test -n "$commit"
for component in "$(rustfmt --version)" "$(cargo clippy --version)"; do
  component_commit="$(sed -n 's/.*(\([0-9a-f]\{7,\}\) .*/\1/p' <<<"$component")"
  test -n "$component_commit"
  [[ "$commit" = "$component_commit"* ]]
done
bash -lic 'command -v rustc cargo rustfmt cargo-clippy'

# The notices of the bundled third-party code are redistributed with it.
for notice in rust/COPYRIGHT.html rust/licenses/MIT.txt cargo/LICENSE-THIRD-PARTY \
  rustfmt/LICENSE-MIT clippy/LICENSE-MIT; do
  test -s "/usr/local/share/doc/${notice}"
done

# A project that calls C covers the linker and the native build tools too.
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cd "$work"
cargo new --vcs none smoke
cd smoke
cat >native.c <<'C'
int native_add(int a, int b) { return a + b; }
C
cat >build.rs <<'RUST'
use std::{env, process::Command};

fn run(command: &mut Command) {
    assert!(command.status().unwrap().success());
}

fn main() {
    let out = env::var("OUT_DIR").unwrap();
    let object = format!("{out}/native.o");
    run(Command::new("clang").args(["-c", "-fPIC", "native.c", "-o", &object]));
    run(Command::new("ar").args(["crs", &format!("{out}/libnative.a"), &object]));
    println!("cargo::rerun-if-changed=native.c");
    println!("cargo::rustc-link-search=native={out}");
    println!("cargo::rustc-link-lib=static=native");
}
RUST
cat >src/main.rs <<'RUST'
use std::ffi::c_int;

unsafe extern "C" {
    fn native_add(a: c_int, b: c_int) -> c_int;
}

fn add(a: c_int, b: c_int) -> c_int {
    // SAFETY: native_add only reads its arguments.
    unsafe { native_add(a, b) }
}

fn main() {
    println!("{}", add(40, 2));
}

#[cfg(test)]
mod tests {
    #[test]
    fn calls_native_code() {
        assert_eq!(super::add(1, 2), 3);
    }
}
RUST
cargo fmt --check
cargo clippy --all-targets -- --deny warnings
cargo build
cargo test
test "$(cargo run --quiet)" = 42

# Installing a binary writes to the default Cargo home.
cargo install --path . --offline
test "$("$HOME/.cargo/bin/smoke")" = 42
