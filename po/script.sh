#!/usr/bin/env nix-shell
#! nix-shell -i bash -p gettext
# Usage: ./po/update-translations.sh [lang ...]

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DOMAIN="gallery"
PO_DIR="$ROOT/po"
POT="$PO_DIR/$DOMAIN.pot"
LANGS=("${@:-ru}")

cd "$ROOT"

mapfile -t qml_files < <(
find . -name '*.qml' \
  -not -path './build/*' \
  -not -path './result/*' \
  | sort
)

if [[ ${#qml_files[@]} -eq 0 ]]; then
  echo "no QML-files" >&2
  exit 1
fi

echo "Extracting strings from ${#qml_files[@]} QML-files"
xgettext \
--from-code=UTF-8 \
--language=JavaScript \
--keyword=i18n:1 \
--keyword=i18nc:1c,2 \
--keyword=i18np:1,2 \
--keyword=i18ncp:1c,2,3 \
--package-name="$DOMAIN" \
--output="$POT" \
"${qml_files[@]}"

for lang in "${LANGS[@]}"; do
  po="$PO_DIR/$lang/$DOMAIN.po"
  mkdir -p "$(dirname "$po")"

  if [[ -f "$po" ]]; then
    echo "Updating $lang"
    msgmerge --update --backup=none --quiet "$po" "$POT"
  else
    echo "Creating $lang"
    msginit --no-translator --locale="$lang" \
    --input="$POT" --output-file="$po"
  fi
done

echo "Done. File msgstr in po/<lang>/$DOMAIN.po"

