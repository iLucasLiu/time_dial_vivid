#!/usr/bin/env bash
# 将静态主页、真实示例截图与 Flutter Release 合并到可部署的目录。
set -euo pipefail
dial_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd -P)"
dial_flutter="${FLUTTER_BIN:-flutter}"
dial_output="$dial_root/build/site"

if [[ $# -gt 1 || (${1:-} != "" && ${1:-} != "--no-pub") ]]; then
  echo "用法: bash tool/build_site.sh [--no-pub]" >&2
  exit 2
fi

cd "$dial_root/example"
if [[ ${1:-} != --no-pub ]]; then
  "$dial_flutter" pub get
fi
"$dial_flutter" build web --release --no-pub --no-web-resources-cdn \
  --output "$dial_output/demo"

# 保留刚构建的示例，清理已从主页源码移除的旧文件。
rsync -a --delete --exclude '/demo/' --exclude '/README.md' \
  "$dial_root/site/" "$dial_output/"
mkdir -p "$dial_output/media"
rsync -a --delete --include '*/' --include 'android-*.webp' --include 'range*.webp' --exclude '*' \
  "$dial_root/doc/screenshots/" "$dial_output/media/"
cp "$dial_root/LICENSE" "$dial_output/LICENSE.txt"

# Pages 构建可使用运行所在的仓库地址；本地预览先指向维护者。
if [[ ${GITHUB_REPOSITORY:-} =~ ^[a-zA-Z0-9_.-]+/[a-zA-Z0-9_.-]+$ ]]; then
  sed "s|https://github.com/iLucasLiu\" data-github|https://github.com/$GITHUB_REPOSITORY\" data-github|g" \
    "$dial_root/site/index.html" > "$dial_output/index.html"
fi
printf '主页构建目录: %s\n' "$dial_output"
