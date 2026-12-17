#!/usr/bin/env bash
set -euo pipefail

root=$(cd -- "$(dirname -- "$0")/.." && pwd)
cd -- "$root"
build_dir="${1:-build/release}"
dist_dir="${2:-dist/linux}"
[[ $(uname -s) == Linux ]] || { echo 'Run this deployment script on Linux.' >&2; exit 1; }
[[ ! -e $dist_dir && ! -L $dist_dir ]] || { echo "Output already exists: $dist_dir" >&2; exit 1; }
cmake -S . -B "$build_dir" -DCMAKE_BUILD_TYPE=Release
cmake --build "$build_dir" --config Release --parallel
mkdir -p -- "$(dirname -- "$dist_dir")"
staging=$(mktemp -d -- "$(dirname -- "$dist_dir")/.deploydemo.XXXXXX")
trap 'rm -rf -- "$staging"' EXIT
cmake --install "$build_dir" --config Release --strip --prefix "$staging"
[[ -x $staging/bin/DeployDemo ]]
if [[ -z $(find "$staging" -name 'libQt6Core.so*' -print -quit) ]]; then
    echo 'Qt runtime missing from the install tree; verify Qt deployment support and kit.' >&2
    exit 1
fi
mv -T -- "$staging" "$dist_dir"
trap - EXIT
printf 'Distribution: %s\nLaunch: %s/bin/DeployDemo\n' "$dist_dir" "$dist_dir"
