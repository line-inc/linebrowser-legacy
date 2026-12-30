#!/bin/sh
# LineBrowser 1.0.7-9x — build script
# Base: RetroZilla 2.2 (SeaMonkey 2.0 fork maintained for Win 9x/ME/2000).
# Idle RAM target: ~35 MB on Win 98 with 64 MB system RAM.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
SHARED="$HERE/../shared"
WORK="${WORK_OVERRIDE:-$HERE/build}"
VER="${VER:-1.0.7-9x}"
TARGET="${TARGET:-Win9x}"
RETROZILLA_URL="${RETROZILLA_URL:-https://github.com/rn10950/RetroZilla/releases/download/2.2/retrozilla-2.2.en-US.win32.installer.exe}"

mkdir -p "$WORK"
cd "$WORK"

echo "==> Download RetroZilla 2.2 installer (~15 MB)"
[ -f retrozilla.exe ] || curl -L --fail --retry 3 -o retrozilla.exe "$RETROZILLA_URL"

echo "==> Extract NSIS payload with 7z"
7z x -y -o"rz" retrozilla.exe
# RetroZilla's NSIS payload lays the whole app under a top-level dir;
# locate retrozilla.exe anywhere in the tree and promote that dir.
appdir="$(find rz -maxdepth 4 -iname 'retrozilla.exe' -printf '%h\n' 2>/dev/null | head -1)"
if [ -z "$appdir" ]; then
  # Fallback: SeaMonkey-style layout with no top-level exe — just use the whole dump
  appdir="rz"
fi
cp -r "$appdir" linebrowser9x
echo "==> Promoted $appdir -> linebrowser9x/"

# Icons + metadata (optional — wine can be flaky in CI)
if command -v rcedit >/dev/null 2>&1 && [ -f linebrowser9x/retrozilla.exe ]; then
  rcedit linebrowser9x/retrozilla.exe \
    --set-icon "$SHARED/linebrowser.ico" \
    --set-version-string "ProductName" "LineBrowser" \
    --set-version-string "FileDescription" "LineBrowser 1.0.7 ($TARGET edition)" \
    --set-version-string "CompanyName" "Line Inc." \
    --set-version-string "LegalCopyright" "(c) 2026 Line Inc. Based on RetroZilla (MPL 1.1)." \
    2>/dev/null || echo "!! rcedit failed — keeping stock icon/metadata, continuing"
fi
cp "$SHARED/linebrowser.ico" linebrowser9x/linebrowser.ico 2>/dev/null || true

# Line defaults
mkdir -p linebrowser9x/defaults/profile linebrowser9x/defaults/pref linebrowser9x/searchplugins
cp "$SHARED/startpage-linebrowser.html" linebrowser9x/defaults/profile/startpage.html
cp "$SHARED/searchplugins/linesearch.xml" linebrowser9x/searchplugins/
cat > linebrowser9x/defaults/pref/01-line-prefs.js <<'PREFJS'
pref("browser.startup.homepage", "https://browser.lineinc.ro/");
pref("browser.search.defaultenginename", "Line Search");
pref("browser.search.selectedEngine", "Line Search");
pref("keyword.URL", "https://browser.lineinc.ro/search?q=");
pref("intl.locale.requested", "ro-RO");
// Trim memory on low-RAM boxes
pref("browser.cache.memory.capacity", 8192);
pref("browser.sessionhistory.max_entries", 10);
PREFJS

# Package: NSIS installer + plain ZIP
if command -v makensis >/dev/null; then
  ( cd "$WORK" && makensis \
      -DVERSION="$VER" \
      -DSOURCE="linebrowser9x" \
      -DTARGET="$TARGET" \
      -DOUTNAME="LineBrowser-${VER}-${TARGET}-Setup.exe" \
      -DLAUNCH_EXE="retrozilla.exe" \
      "$SHARED/installer.nsi" ) || true
fi
zip -r -9 "LineBrowser-${VER}-${TARGET}.zip" linebrowser9x/ >/dev/null
echo "==> Done. Output in: $WORK"
ls -lh "$WORK"/*.exe "$WORK"/*.zip 2>/dev/null || true
