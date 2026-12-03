#!/usr/bin/env bash
set -euo pipefail

repo_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
package="${ANTO426_MATERIAL_NPM_PACKAGE:-@material-symbols/svg-300}"
version="${ANTO426_MATERIAL_NPM_VERSION:-0.49.0}"

rm -rf "$repo_dir/vendor"
mkdir -p "$repo_dir/vendor"

npm pack "$package@$version" --pack-destination "$repo_dir/vendor" >/dev/null
tarball="$(find "$repo_dir/vendor" -maxdepth 1 -type f -name '*.tgz' | head -n1)"

mkdir -p "$repo_dir/vendor/source"
tar -xzf "$tarball" -C "$repo_dir/vendor/source" --strip-components=1
rm -f "$tarball"

printf 'updated vendor/source from %s@%s\n' "$package" "$version"

