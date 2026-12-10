# Project Retro — Licensing and Content Notes

Project Retro is intended to be open source from the first release. The specific license has not been chosen yet; add a `LICENSE` before the first public release.

## Third-party code and binaries

- Emulator cores, emulator apps, and any bundled C/C++ libraries must be reviewed for license, redistribution rights, and build requirements before they are added. Do not assume a core is embeddable just because it runs on another platform.
- Third-party Swift packages/libraries (image caching, ZIP extraction, etc.) require license notices where their licenses demand them.
- Keep a `THIRD_PARTY_NOTICES`/credits file once dependencies and cores are chosen.
- This repository contains no core binaries, emulator apps, frameworks, or ROMs.

## Game content

- Only import games the user owns or has the legal right to use.
- Support homebrew, public-domain, freely licensed, and otherwise authorized content.
- Do not build for scraping piracy sites or redistributing unauthorized ROMs.
- A URL is not a source: a source adapter must know the site's structure and the license/trust level of its content.
- Original ROM files remain untouched unless the user explicitly chooses to manage/replace them.

## User data

Library files, save states, and downloads are user data. Keep them out of version control (`.gitignore` covers common ROM/save/state patterns and app data folders).