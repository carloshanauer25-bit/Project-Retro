# Project Retro — Licensing and Content Notes

Project Retro is intended to be open source from the first release. The specific license has not been chosen yet; add a `LICENSE` before the first public release.

## Third-party code and binaries

- Emulator cores, emulator apps, and any bundled C/C++ libraries must be reviewed for license, redistribution rights, and build requirements before they are added. Do not assume a core is embeddable just because it runs on another platform.
- Third-party Swift packages/libraries (image caching, ZIP extraction, etc.) require license notices where their licenses demand them.
- Keep a `THIRD_PARTY_NOTICES`/credits file once dependencies and cores are chosen.
- This repository contains no core binaries, emulator apps, frameworks, or ROMs.

## Candidate emulator licenses (for the About page and planning)

These are published licenses recorded from each project. They are attribution/planning data, not legal clearance.

| Candidate | Published license | Notes |
|---|---|---|
| Delta | AGPL-3.0 | Full emulator app with its own cores and dependencies. Delta's original-code permission and Apple App Store conditions must be honored. Cores/dependencies have separate licenses. |
| Manic Emu | AGPL-3.0; bundled cores/dependencies vary | Open-source all-in-one frontend with broad coverage, including arcade and MS-DOS; no Switch in its current supported list. Some platforms use external emulators. Verify build/toolchain, redistribution, and third-party terms. No ROMs/ISOs/BIOS included. |
| MeloNX | GPL-3.0 | Open-source Switch emulator based on Ryujinx; Ryujinx-based code and dependencies have separate terms. Verify iOS build, JIT/non-JIT behavior, availability, and redistribution. No firmware/keys/ROM included. |
| PPSSPP | GPL-2.0-or-later | Full emulator app. PSP may not require JIT for full speed on modern iPhones; verify. |
| RetroArch | GPL-3.0 frontend; cores vary | Frontend is GPL-3.0; the libretro API is MIT. Individual cores vary, including some non-commercial or restricted cores. Do not assume every core is redistributable. |
| DolfiniOS | GPL-2.0-or-later / GPLv3-compatible aggregate | Full emulator app based on Dolphin. This corrects the earlier "DolfiNOS / Dreamcast" entry; it is for GameCube/Wii. |
| Provenance | BSD-3-Clause app; bundled cores vary | Full-app frontend that bundles 60+ cores under GPL, LGPL, MIT/BSD, and other licenses. Check each core's own terms. |

Before bundling or launching a full emulator app, confirm: (1) the exact version and license, (2) whether redistribution and app-store distribution are allowed, (3) whether the app or any core requires a license fee or written permission, and (4) which attribution/notice must ship with the app.

The current Manic target is embedded Manic, not a separate-app handoff. That changes the licensing review: a fork/merge or link-framework build is a combined work, and AGPL-3.0 source/relinking/copyleft obligations may apply to Project Retro. A Manic `.app` bundled and launched as a separate app is not embedding; that remains the companion handoff. See `docs/EMBEDDED_MANIC.md` for the artifact and acceptance gates. No Manic binary, core, or framework is vendored.

The system coverage matrix in `docs/CORES.md` adds more candidate families. Those candidates also have their own licenses, build requirements, and distribution terms; they must be reviewed before any are bundled or launched. The per-system gap checklist is in `docs/PLAY_REQUIREMENTS.md`.

## Game content

- Only import games the user owns or has the legal right to use.
- Support homebrew, public-domain, freely licensed, and otherwise authorized content.
- Do not build for scraping piracy sites or redistributing unauthorized ROMs.
- A URL is not a source: a source adapter must know the site's structure and the license/trust level of its content.
- Original ROM files remain untouched unless the user explicitly chooses to manage/replace them.

## User data

Library files, save states, and downloads are user data. Keep them out of version control (`.gitignore` covers common ROM/save/state patterns and app data folders).