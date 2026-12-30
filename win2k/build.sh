#!/bin/sh
# LineBrowser 1.0.7-2k — Windows 2000 edition
# Base: K-Meleon 75.1 (last version still booting on Win 2000, Gecko 60 ESR).
# Identical rebrand + prefs flow to the XP build; differs only in the base
# archive and the installer OS check.
exec "$(dirname "$0")"/../winxp/build.sh \
  KMELEON_URL=https://kmeleonbrowser.org/forum/attachments/kmeleon75-win2k-7z \
  VER=1.0.7-2k TARGET=Win2000
