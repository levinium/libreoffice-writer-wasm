#!/bin/bash
# English spelling and closer fonts. Usage: extras.sh engine-folder dictionaries-en-folder (full paths)
set -euo pipefail; here=$(cd "$(dirname "$0")" && pwd); . "$here/fonts.env"; raw=https://raw.githubusercontent.com/google/fonts/$FONTS_COMMIT/ofl; work=$(mktemp -d); cd "$work"
while read -r _ f; do
  mkdir -p "${f%/*}"; curl -gfsSL --retry 5 "$raw/$(printf %s "$f" | sed 's/\[/%5B/;s/\]/%5D/')" > "$f"
  curl -fsSL --retry 5 "$raw/${f%/*}/OFL.txt" > "$1/LICENSE-font-${f%/*}.txt"
done < "$here/fonts.sha256"
sha256sum --quiet -c "$here/fonts.sha256"; mkdir all; cp */*.ttf all/
[ -n "${PY:-}" ] || { python3 -m venv venv; PY=$PWD/venv/bin/python; "$PY" -m pip -q install fonttools==4.69.1; }
"$PY" "$here/extras.py" "$1" "$2" all; cp "$2/license.txt" "$1/LICENSE-dictionary.txt"; cd /; rm -rf "$work"
