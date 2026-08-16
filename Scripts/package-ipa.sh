#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 2 ]]; then
  echo "Usage: $0 <path-to-app> <output-ipa>" >&2
  exit 64
fi

app_path="$1"
output_ipa="$2"

if [[ ! -d "$app_path" || "${app_path##*.}" != "app" ]]; then
  echo "Expected an .app bundle: $app_path" >&2
  exit 65
fi

work_dir="$(mktemp -d)"
trap 'rm -rf "$work_dir"' EXIT
mkdir -p "$work_dir/Payload"
cp -R "$app_path" "$work_dir/Payload/"

mkdir -p "$(dirname "$output_ipa")"
output_ipa="$(cd "$(dirname "$output_ipa")" && pwd)/$(basename "$output_ipa")"
rm -f "$output_ipa"
(
  cd "$work_dir"
  /usr/bin/zip -qry "$output_ipa" Payload
)

echo "Created $output_ipa"
