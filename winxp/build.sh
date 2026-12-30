#!/bin/sh
# LineBrowser 1.0.7-xp — build script
# Base: K-Meleon 76.4.5 (Gecko 68 ESR backend, TLS 1.3, Win XP SP3+)
# Idle RAM target: ~60 MB on Win XP with 256 MB RAM.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
SHARED="$HERE/../shared"
WORK="${WORK_OVERRIDE:-$HERE/build}"
KMELEON_URL="${KMELEON_URL:-https://downloads.sourceforge.net/project/kmeleon/k-meleon/75.1/K-Meleon75.1.exe}"
VER="${VER:-1.0.7-xp}"
TARGET="${TARGET:-WinXP}"

mkdir -p "$WORK"
cd "$WORK"

echo "==> Download K-Meleon (~20 MB) from $KMELEON_URL"
case "$KMELEON_URL" in
  *.7z) EXT=7z ;;
  *.zip) EXT=zip ;;
  *) EXT=exe ;;
esac
[ -f "kmeleon.$EXT" ] || curl -L --fail --retry 3 -o "kmeleon.$EXT" "$KMELEON_URL"

echo "==> Extract + rebrand"
# NSIS installer, 7z archive and zip all unpack cleanly with 7z x
7z x -y -o"km" "kmeleon.$EXT"
# NSIS installers put payload in $_OUTDIR or $INSTDIR subtree; move the
# deepest dir that contains k-meleon.exe to linebrowserxp.
if [ -f km/k-meleon.exe ]; then
  mv km linebrowserxp
else
  real="$(find km -maxdepth 4 -name k-meleon.exe -printf '%h\n' 2>/dev/null | head -1)"
  [ -n "$real" ] || { echo "!! k-meleon.exe not found in archive"; find km -maxdepth 4 -type f | head; exit 1; }
  mv "$real" linebrowserxp
fi

# Icons + resource metadata via rcedit (optional — wine can be flaky in CI)
if command -v rcedit >/dev/null 2>&1; then
  rcedit linebrowserxp/k-meleon.exe \
    --set-icon "$SHARED/linebrowser.ico" \
    --set-version-string "ProductName" "LineBrowser" \
    --set-version-string "FileDescription" "LineBrowser 1.0.7 ($TARGET edition)" \
    --set-version-string "CompanyName" "Line Inc." \
    --set-version-string "LegalCopyright" "(c) 2026 Line Inc. Based on K-Meleon (MPL 2.0)." \
    2>/dev/null || echo "!! rcedit failed — keeping stock icon/metadata, continuing"
fi
# Belt & braces: drop the icon as a sibling file so the NSIS installer can
# at least install our icon shortcut alongside the stock binary.
cp "$SHARED/linebrowser.ico" linebrowserxp/linebrowser.ico

# Line defaults — create the directories that K-Meleon's various builds don't
# ship empty (defaults/, defaults/pref/, searchplugins/ differ across 1.5/75/76).
mkdir -p linebrowserxp/defaults/pref linebrowserxp/searchplugins
cp "$SHARED/startpage-linebrowser.html" linebrowserxp/defaults/startpage.html
cp "$SHARED/searchplugins/linesearch.xml" linebrowserxp/searchplugins/

cat > linebrowserxp/defaults/pref/line-prefs.js <<'PREFJS'
pref("browser.startup.homepage", "https://browser.lineinc.ro/");
pref("browser.search.defaultenginename", "Line Search");
pref("keyword.URL", "https://browser.lineinc.ro/search?q=");
pref("browser.cache.memory.capacity", 16384);
pref("intl.locale.requested", "ro-RO");
PREFJS

# Package
# NSIS resolves relative paths from its CWD, so we must run it from $WORK
# where linebrowserxp/ lives, not from the shared/ directory.
if command -v makensis >/dev/null; then
  ( cd "$WORK" && makensis \
      -DVERSION="$VER" \
      -DSOURCE="linebrowserxp" \
      -DTARGET="$TARGET" \
      -DOUTNAME="LineBrowser-${VER}-${TARGET}-Setup.exe" \
      "$SHARED/installer.nsi" ) || true
fi
zip -r -9 "LineBrowser-${VER}-${TARGET}.zip" linebrowserxp/ >/dev/null
echo "==> Done. Output in: $WORK"
ls -lh "$WORK"/*.exe "$WORK"/*.zip 2>/dev/null || true
