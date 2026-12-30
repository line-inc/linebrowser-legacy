#!/bin/sh
# LineBrowser 1.0.7-9x — build script
# Base: RetroZilla 2.2 (SeaMonkey 2.0 fork maintained for Win 9x/ME/2000)
# Idle RAM target: ~35 MB on Win 98 with 64 MB system RAM.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
SHARED="$HERE/../shared"
WORK="$HERE/build"
VER="1.0.7-9x"

RETROZILLA_URL="https://github.com/rn10950/RetroZilla/releases/download/2.2/retrozilla-2.2.en-US.win32.installer.exe"

mkdir -p "$WORK"
cd "$WORK"

echo "==> Download RetroZilla 2.2 installer (~15 MB)"
[ -f retrozilla.exe ] || curl -L --fail --retry 3 -o retrozilla.exe "$RETROZILLA_URL"

echo "==> Extract 7z + patch branding"
7z x -y -o"rz" retrozilla.exe nonrelocatable/ 2>/dev/null || true
cp -r rz/nonrelocatable linebrowser9x/

# Icon replacement (wrestool/rcedit on .exe files)
cp "$SHARED/linebrowser.ico" linebrowser9x/retrozilla.exe.ico
if command -v rcedit >/dev/null; then
  rcedit linebrowser9x/retrozilla.exe \
    --set-icon linebrowser9x/retrozilla.exe.ico \
    --set-version-string "ProductName" "LineBrowser" \
    --set-version-string "FileDescription" "LineBrowser 1.0.7 (Windows 9x edition)" \
    --set-version-string "CompanyName" "Line Inc." \
    --set-version-string "LegalCopyright" "(c) 2026 Line Inc. Based on RetroZilla (MPL 1.1)."
fi

# Rebrand chrome/, remove Mozilla about-pages
rm -rf linebrowser9x/chrome/branding || true
cp -r "$SHARED/branding-common" linebrowser9x/chrome/branding
cp "$SHARED/startpage-linebrowser.html" linebrowser9x/defaults/profile/startpage.html

# Default search engine: Line Search
cp "$SHARED/searchplugins/linesearch.xml" linebrowser9x/searchplugins/
cat > linebrowser9x/defaults/pref/01-line-prefs.js <<'PREFJS'
// LineBrowser 1.0.7-9x defaults
pref("browser.startup.homepage", "https://browser.lineinc.ro/");
pref("browser.search.defaultenginename", "Line Search");
pref("browser.search.selectedEngine", "Line Search");
pref("keyword.URL", "https://browser.lineinc.ro/search?q=");
pref("intl.locale.requested", "ro-RO");
// Trim memory on low-RAM boxes
pref("browser.cache.memory.capacity", 8192);
pref("browser.sessionhistory.max_entries", 10);
PREFJS

# Build the installer (NSIS)
echo "==> Build NSIS installer"
if command -v makensis >/dev/null; then
  makensis -DVERSION="$VER" -DSOURCE=linebrowser9x "$SHARED/installer.nsi"
else
  echo "makensis not found — repacking as ZIP instead"
  zip -r -9 "LineBrowser-${VER}-Win95-98-ME.zip" linebrowser9x/
fi

echo "==> Done: $WORK/LineBrowser-${VER}-Win95-98-ME.{exe,zip}"
