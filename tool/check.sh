#!/usr/bin/env bash
# 组件和示例使用调用方指定的同一个 Flutter SDK。
set -euo pipefail
dial_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
dial_flutter="${FLUTTER_BIN:-flutter}"

if [[ $# -gt 1 || (${1:-} != "" && ${1:-} != "--site") ]]; then
  echo "用法: bash tool/check.sh [--site]" >&2
  exit 2
fi

cd "$dial_root"
"$dial_flutter" pub get
"$dial_flutter" analyze --no-pub
"$dial_flutter" test --no-pub --reporter expanded

cd example
"$dial_flutter" pub get
"$dial_flutter" analyze --no-pub
"$dial_flutter" test --no-pub --reporter expanded

if [[ ${1:-} == --site ]]; then
  bash "$dial_root/tool/build_site.sh" --no-pub
fi
