#!/usr/bin/env python3
"""Verify the Project Retro scaffold without building iOS.

Checks that required files exist and are non-empty, that the core data models
and service protocols are declared, and that no SwiftUI/UI implementation or
emulator/build binaries have been added yet.
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "ProjectRetro"

REQUIRED_FILES = [
    "README.md",
    ".gitignore",
    "docs/ARCHITECTURE.md",
    "docs/MILESTONES.md",
    "docs/tasks.md",
    "docs/CORES.md",
    "docs/LICENSING.md",
    "Scripts/verify_scaffold.py",
    "ProjectRetro/App/DependencyContainer.swift",
    "ProjectRetro/App/AppConfiguration.swift",
    "ProjectRetro/Core/Errors/AppError.swift",
    "ProjectRetro/Core/Logging/RetroLogger.swift",
    "ProjectRetro/Core/Networking/NetworkClient.swift",
    "ProjectRetro/Core/Storage/FileStorage.swift",
    "ProjectRetro/Core/Database/Database.swift",
    "ProjectRetro/Core/Models/Game.swift",
    "ProjectRetro/Core/Models/GameFile.swift",
    "ProjectRetro/Core/Models/ConsoleSystem.swift",
    "ProjectRetro/Core/Models/PlaySession.swift",
    "ProjectRetro/Core/Models/SaveState.swift",
    "ProjectRetro/Core/Models/GameCollection.swift",
    "ProjectRetro/Core/Models/Source.swift",
    "ProjectRetro/Core/Models/Download.swift",
    "ProjectRetro/Emulation/CoreAPI/EmulatorCore.swift",
    "ProjectRetro/Emulation/CoreAPI/EmulatorCoreRuntime.swift",
    "ProjectRetro/Emulation/CoreAPI/EmulatorAdapter.swift",
    "ProjectRetro/Emulation/CoreManager/CoreManager.swift",
    "ProjectRetro/Emulation/SaveStates/SaveStateStore.swift",
    "ProjectRetro/Sources/SourceAPI/SourceGame.swift",
    "ProjectRetro/Sources/SourceAPI/GameSource.swift",
    "ProjectRetro/Sources/SourceAPI/DownloadableGameSource.swift",
    "ProjectRetro/Sources/SourceAPI/SourceCapabilities.swift",
    "ProjectRetro/Sources/SourceAPI/SourceManager.swift",
    "ProjectRetro/Themes/ThemeEngine/Theme.swift",
    "ProjectRetro/Themes/LayoutEngine/HomeLayout.swift",
    "ProjectRetro/Resources/Assets.xcassets/Contents.json",
    "ProjectRetro/Resources/README.md",
    "ProjectRetro/Resources/DefaultSources/README.md",
    "ProjectRetro/Resources/DefaultThemes/README.md",
]

MODELS = {
    "ProjectRetro/Core/Models/Game.swift": "Game",
    "ProjectRetro/Core/Models/GameFile.swift": "GameFile",
    "ProjectRetro/Core/Models/ConsoleSystem.swift": "ConsoleSystem",
    "ProjectRetro/Core/Models/PlaySession.swift": "PlaySession",
    "ProjectRetro/Core/Models/SaveState.swift": "SaveState",
    "ProjectRetro/Core/Models/GameCollection.swift": "GameCollection",
    "ProjectRetro/Core/Models/Source.swift": "Source",
    "ProjectRetro/Core/Models/Download.swift": "Download",
    "ProjectRetro/Emulation/CoreAPI/EmulatorCore.swift": "EmulatorCore",
    "ProjectRetro/Themes/ThemeEngine/Theme.swift": "Theme",
    "ProjectRetro/Themes/LayoutEngine/HomeLayout.swift": "HomeLayout",
    "ProjectRetro/Core/Models/Playlist.swift": "Playlist",
    "ProjectRetro/Core/Models/Track.swift": "Track",
    "ProjectRetro/Sources/SourceAPI/SourceGame.swift": "SourceGame",
}

PROTOCOLS = {
    "ProjectRetro/Emulation/CoreAPI/EmulatorCoreRuntime.swift": "EmulatorCoreRuntime",
    "ProjectRetro/Emulation/CoreAPI/EmulatorAdapter.swift": "EmulatorAdapter",
    "ProjectRetro/Emulation/CoreManager/CoreManager.swift": "CoreManager",
    "ProjectRetro/Emulation/SaveStates/SaveStateStore.swift": "SaveStateStore",
    "ProjectRetro/Sources/SourceAPI/GameSource.swift": "GameSource",
    "ProjectRetro/Sources/SourceAPI/DownloadableGameSource.swift": "DownloadableGameSource",
    "ProjectRetro/Sources/SourceAPI/SourceManager.swift": "SourceManager",
}

FORBIDDEN_SWIFT_MARKERS = [
    "import SwiftUI",
    "import UIKit",
    "@main",
]

FORBIDDEN_ARTIFACT_PATTERNS = [
    "*.framework",
    "*.dylib",
    "*.a",
    "*.zip",
    "*.ipa",
    "*.xcodeproj",
    "*.xcworkspace",
    "*.car",
]


def fail(errors: list[str], message: str) -> None:
    errors.append(message)


def main() -> int:
    errors: list[str] = []

    for relative in REQUIRED_FILES:
        path = ROOT / relative
        if not path.is_file():
            fail(errors, f"missing file: {relative}")
        elif path.stat().st_size == 0:
            fail(errors, f"empty file: {relative}")

    for relative, declaration in {**MODELS, **PROTOCOLS}.items():
        path = ROOT / relative
        if not path.is_file():
            continue
        text = path.read_text(encoding="utf-8")
        keyword = "protocol" if relative.endswith(("GameSource.swift", "DownloadableGameSource.swift", "SourceManager.swift", "EmulatorCoreRuntime.swift", "EmulatorAdapter.swift", "CoreManager.swift", "SaveStateStore.swift")) else "struct"
        if f"{keyword} {declaration}" not in text:
            fail(errors, f"{relative} does not declare `{keyword} {declaration}`")

    swift_files = sorted(SOURCE.rglob("*.swift"))
    for path in swift_files:
        text = path.read_text(encoding="utf-8")
        for marker in FORBIDDEN_SWIFT_MARKERS:
            if marker in text:
                fail(errors, f"UI/build marker {marker!r} found in {path.relative_to(ROOT)}")

    for pattern in FORBIDDEN_ARTIFACT_PATTERNS:
        for path in ROOT.rglob(pattern):
            if ".git" in path.parts:
                continue
            fail(errors, f"build/emulator artifact present: {path.relative_to(ROOT)}")

    if not any(path.suffix == ".json" for path in (ROOT / "ProjectRetro/Resources").rglob("*")):
        fail(errors, "Resources/Assets.xcassets/Contents.json is missing")

    swift_count = len(swift_files)
    print(f"checked files: {len(REQUIRED_FILES)} required")
    print(f"swift source files: {swift_count}")
    print(f"models declared: {len(MODELS)}")
    print(f"protocols declared: {len(PROTOCOLS)}")

    if errors:
        print("\nFAILED:")
        for error in errors:
            print(f"  - {error}")
        return 1

    print("\nOK: scaffold verified; no UI, binaries, or Xcode projects present.")
    return 0


if __name__ == "__main__":
    sys.exit(main())