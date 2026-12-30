# LineBrowser Legacy

Line-branded web browsers for Windows 95, 98, ME, 2000, XP. Built on the
lightest Gecko / Trident-compatible engines that still run on each era so
RAM usage stays close to what the hardware can spare.

## Base engines

| LineBrowser build  | Target OS                      | Base             | Download | Idle RAM |
|--------------------|--------------------------------|------------------|----------|----------|
| 1.0.7-9x           | Windows 95 / 98 / 98SE / ME    | RetroZilla 2.2   | ~11 MB   | ~35 MB   |
| 1.0.7-2k           | Windows 2000                   | K-Meleon 1.5.4   | ~7 MB    | ~55 MB   |
| 1.0.7-xp           | Windows XP (SP3)               | K-Meleon 75.1    | ~31 MB   | ~60 MB   |
| 1.0.7              | Windows 7 / 8 / 8.1 (existing) | Chromium ESR     | ~90 MB   | ~180 MB  |
| 1.0.7              | Windows 10 / 11 (existing)     | Chromium current | ~100 MB  | ~220 MB  |

RetroZilla and K-Meleon are both actively-maintained forks of old Mozilla
releases, kept building for the OSes they target. They support modern-ish
TLS (TLS 1.2 for RetroZilla, TLS 1.3 for K-Meleon 76), which is why they
survive on today's web; Firefox 2.x / 3.6 (also on XP) have dropped off
because they cannot TLS-handshake with 2026 sites.

## Build pipeline (per-target)

1. Grab the vendor's installer / portable ZIP.
2. Replace the vendor branding (icons, EULA, startpage) with Line Inc.'s.
3. Prefill the Line Search engine (browser.lineinc.ro/opensearch.xml) as
   the default and only pre-shipped engine.
4. Prefill a minimal set of bookmarks (Line Inc., LineOS, Suport).
5. Repack as an installer + a portable ZIP.

## Update channel

Each build points at `https://lineinc.ro/linebrowser/legacy/<os>/update.rdf`
(RetroZilla / K-Meleon speak the old Mozilla update XML). The server
publishes signed update packages whenever the underlying engine ships a
TLS or security fix.

## Why not Mypal / Supermium

Mypal 68 and Supermium both run on XP but use ~250 MB and ~400 MB of RAM
respectively on idle — more than the whole OS on the hardware class this
project targets. K-Meleon's Gecko-75 backend ships the same security
fixes without the Electron-era bloat.

