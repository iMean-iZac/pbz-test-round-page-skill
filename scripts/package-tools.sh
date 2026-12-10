#!/usr/bin/env bash
# Packages the in-game dev tools into a zip laid out like the game folder, so it can be extracted
# straight into the folder that holds ProjectPBZ:
#   pbz-dev-tools-<tag>.zip
#     ProjectPBZ/PBZModLoader/watch-log.ps1   live colour viewer for loader.log
# and writes SHA256SUMS next to the zip with the zip's hash (published as a release asset, and
# pinned by mod repositories that download the tools into their dev builds).
#
# Usage: scripts/package-tools.sh <tag> [output-dir]
# Run from the repository root. Used by .github/workflows/ci.yml and release.yml.
set -euo pipefail

TAG="$1"
OUT="${2:-.}"
ZIP="pbz-dev-tools-$TAG.zip"
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
TOOLS=(skills/pbz-test-round-page/assets/watch-log.ps1)

mkdir -p "$STAGE/ProjectPBZ/PBZModLoader" "$OUT"
for file in "${TOOLS[@]}"; do
    test -f "$file" || { echo "error: $file not found" >&2; exit 1; }
    cp "$file" "$STAGE/ProjectPBZ/PBZModLoader/"
done

OUT_ABS="$(cd "$OUT" && pwd)"
rm -f "$OUT_ABS/$ZIP"
# Fixed timestamps, so the same files always give the same zip and the same hash.
find "$STAGE" -exec touch -h -d '2000-01-01T00:00:00Z' {} +
(cd "$STAGE" && find ProjectPBZ | LC_ALL=C sort | zip -qX "$OUT_ABS/$ZIP" -@)

LISTING="$(unzip -Z1 "$OUT_ABS/$ZIP")"
for file in "${TOOLS[@]}"; do
    grep -qx "ProjectPBZ/PBZModLoader/$(basename "$file")" <<<"$LISTING" || { echo "error: $(basename "$file") missing from $ZIP" >&2; exit 1; }
done
if grep -q '^ProjectPBZ/PBZModLoader/mods/' <<<"$LISTING"; then
    echo "error: tools must not go into mods/, the loader would try to load them" >&2; exit 1
fi

(cd "$OUT_ABS" && sha256sum -- "$ZIP" > SHA256SUMS && sha256sum --quiet -c SHA256SUMS)
echo "$LISTING"
echo "packaged $OUT_ABS/$ZIP"
cat "$OUT_ABS/SHA256SUMS"
