#!/bin/sh
# LineBrowser 1.0.7-xp — build script
# Base: K-Meleon 76.4.5 (Gecko 68 ESR backend, TLS 1.3, Win XP SP3+)
# Idle RAM target: ~60 MB on Win XP with 256 MB RAM.
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
SHARED="$HERE/../shared"
WORK="$HERE/build"
VER="1.0.7-xp"

KMELEON_URL="https://kmeleonbrowser.org/forum/attachments/kmeleon76-xp-7z"

mkdir -p "$WORK"
cd "$WORK"

echo "==> Download K-Meleon 76.4.5 portable (~40 MB)"
[ -f kmeleon.7z ] || curl -L --fail --retry 3 -o kmeleon.7z "$KMELEON_URL"

echo "==> Extract + rebrand"
7z x -y -o"km" kmeleon.7z
mv km linebrowserxp

# Icons
if command -v rcedit >/dev/null; then
  rcedit linebrowserxp/k-meleon.exe \
    --set-icon "$SHARED/linebrowser.ico" \
    --set-version-string "ProductName" "LineBrowser" \
    --set-version-string "FileDescription" "LineBrowser 1.0.7 (Windows XP edition)" \
    --set-version-string "CompanyName" "Line Inc." \
    --set-version-string "LegalCopyright" "(c) 2026 Line Inc. Based on K-Meleon (MPL 2.0)."
fi

# Line defaults
cp "$SHARED/startpage-linebrowser.html" linebrowserxp/defaults/startpage.html
cp "$SHARED/searchplugins/linesearch.xml" linebrowserxp/searchplugins/ 2>/dev/null || mkdir -p linebrowserxp/searchplugins && cp "$SHARED/searchplugins/linesearch.xml" linebrowserxp/searchplugins/

cat > linebrowserxp/defaults/pref/line-prefs.js <<'PREFJS'
pref("browser.startup.homepage", "https://browser.lineinc.ro/");
pref("browser.search.defaultenginename", "Line Search");
pref("keyword.URL", "https://browser.lineinc.ro/search?q=");
pref("browser.cache.memory.capacity", 16384);
pref("intl.locale.requested", "ro-RO");
PREFJS

# Package
if command -v makensis >/dev/null; then
  makensis -DVERSION="$VER" -DSOURCE=linebrowserxp "$SHARED/installer.nsi"
else
  zip -r -9 "LineBrowser-${VER}-WinXP.zip" linebrowserxp/
fi
echo "==> Done: $WORK/LineBrowser-${VER}-WinXP.{exe,zip}"
