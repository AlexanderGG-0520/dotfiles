#!/usr/bin/env bash
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
cache="$here/../.cache/shoji-color"
source_dir="$cache/source"
target_dir=$(realpath -m "${CARGO_TARGET_DIR:-$source_dir/target}")
revision=3e64187b50fb0e816a16eaa7b9f4dad0d6b22239
if [[ -e "$source_dir" ]]; then
    echo "Remove $source_dir before rebuilding; existing files were left untouched." >&2
    exit 1
fi
mkdir -p "$cache"
git clone --no-checkout https://github.com/zonicisalive/wl-gammactl-rust.git "$source_dir"
git -C "$source_dir" checkout --detach "$revision"
git -C "$source_dir" apply "$here/wl-gammactl.patch"
cp "$here/Cargo.lock" "$source_dir/Cargo.lock"
cargo test --locked --release --target-dir "$target_dir" --manifest-path "$source_dir/Cargo.toml"
cargo build --locked --release --target-dir "$target_dir" --manifest-path "$source_dir/Cargo.toml"
cp "$target_dir/release/wl-gammactl-rust" "$cache/wl-gammactl-rust.new"
mv "$cache/wl-gammactl-rust.new" "$cache/wl-gammactl-rust"
