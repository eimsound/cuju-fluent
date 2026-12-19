#!/usr/bin/env bash
# Build the bilingual Zensical documentation site into repo-root site/
# (English at site/, Simplified Chinese at site/zh/).
# Requires uv on PATH.
set -euo pipefail

repo_root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)
staging_dir="$repo_root/docs/site"
output_dir="$repo_root/site"

if ! command -v uv >/dev/null 2>&1; then
  echo "build-docs: uv is required but was not found on PATH" >&2
  exit 1
fi

cleanup() {
  rm -rf -- "$staging_dir"
}
trap cleanup EXIT

cd -- "$repo_root"
rm -rf -- "$staging_dir"

uv run --project docs zensical build -f docs/zensical.toml --clean --strict
uv run --project docs zensical build -f docs/zensical.zh.toml --clean --strict

rm -rf -- "$output_dir"
mv -- "$staging_dir" "$output_dir"
