#!/bin/sh
# LineBrowser 1.0.7-2k — Windows 2000 edition
# Base: K-Meleon 1.5.4 — last release that still boots on Win 2000 (Gecko 1.9.1).
# Modern TLS is not available so sites that need TLS 1.2 won't open: the Line
# start page uses HTTP for internal services and HTTPS everywhere else.
# Delegates to the XP build with Win2k-specific env vars; WORK_OVERRIDE
# keeps the output under win2k/build/ so the CI's per-variant artifact
# upload picks the files up from the right directory.
HERE="$(cd "$(dirname "$0")" && pwd)"
export KMELEON_URL="https://downloads.sourceforge.net/project/kmeleon/k-meleon/1.5.4/K-Meleon1.5.4en-US.exe"
export VER="1.0.7-2k"
export TARGET="Win2000"
export WORK_OVERRIDE="$HERE/build"
exec sh "$HERE/../winxp/build.sh"
