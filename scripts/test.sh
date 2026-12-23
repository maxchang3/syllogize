#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
fonts=$(mktemp -d "${TMPDIR:-/tmp}/syllogize-test-fonts.XXXXXX")
trap 'rm -rf "$fonts"' EXIT

curl -fsSL \
  'https://raw.githubusercontent.com/google/fonts/ba5b6e57f9ba58c967fbe54dafb5eaa12fcc77c9/ofl/notonaskharabic/NotoNaskhArabic%5Bwght%5D.ttf' \
  -o "$fonts/NotoNaskhArabic.ttf"
curl -fsSL \
  'https://raw.githubusercontent.com/notofonts/noto-cjk/Serif2.003/Serif/OTF/SimplifiedChinese/NotoSerifCJKsc-Regular.otf' \
  -o "$fonts/NotoSerifCJKsc-Regular.otf"

tt --root "$root" --no-use-system-fonts --font-path "$fonts" run --warnings promote "$@"
