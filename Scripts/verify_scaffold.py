#!/usr/bin/env python3
"""Verify the Project Retro SwiftUI prototype without building iOS.

Checks required files, data models, protocols, the design lock, SwiftUI app
entry points, brace balance, and the absence of build/emulator binaries.
It does not compile or run the app.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "ProjectRetro"

REQUIRED_FILES = [
    "README.md",
    ".gitignore",
    "design.md",
    "project.yml",
    "docs/ARCHITECTURE.md",
    "docs/MILESTONES.md",
    "docs/tasks.md",
    "docs/CORES.md",
    "docs/LICENSING.md",
    "Scripts/verify_scaffold.py",
    "ProjectRetro/App/DependencyContainer.swift",
    "ProjectRetro/App/AppConfiguration.swift",
    "ProjectRetro/App/AppContainer.swift",
    "ProjectRetro/App/ProjectRetroApp.swift",
    "ProjectRetro/App/RootView.swift",
    "ProjectRetro/Core/Errors/AppError.swift",
    "ProjectRetro/Core/Logging/RetroLogger.swift",
    "ProjectRetro/Core/Logging/ConsoleLogger.swift",
    "ProjectRetro/Core/Networking/NetworkClient.swift",
    "ProjectRetro/Core/Networking/URLSessionNetworkClient.swift",
    "ProjectRetro/Core/Storage/FileStorage.swift",
    "ProjectRetro/Core/Storage/JSONFileStore.swift",
    "ProjectRetro/Core/Storage/ManagedFileStorage.swift",
    "ProjectRetro/Core/Storage/JSONFileDatabase.swift",
    "ProjectRetro/Core/Storage/Checksum.swift",
    "ProjectRetro/Core/Database/Database.swift",
    "ProjectRetro/Core/Models/Game.swift",
    "ProjectRetro/Core/Models/GameFile.swift",
    "ProjectRetro/Core/Models/ConsoleSystem.swift",
    "ProjectRetro/Core/Models/SystemCatalog.swift",
    "ProjectRetro/Core/Models/LibraryData.swift",
    "ProjectRetro/Core/Models/AppSettings.swift",
    "ProjectRetro/Core/Models/PlaySession.swift",
    "ProjectRetro/Core/Models/SaveState.swift",
    "ProjectRetro/Core/Models/GameCollection.swift",
    "ProjectRetro/Core/Models/Source.swift",
    "ProjectRetro/Core/Models/Download.swift",
    "ProjectRetro/Core/Downloads/DownloadManager.swift",
    "ProjectRetro/Core/Models/Playlist.swift",
    "ProjectRetro/Core/Models/Track.swift",
    "ProjectRetro/Core/Stores/LibraryStore.swift",
    "ProjectRetro/Core/Stores/SettingsStore.swift",
    "ProjectRetro/Core/Support/SampleLibrary.swift",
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
    "ProjectRetro/Themes/ThemeEngine/ThemeColor.swift",
    "ProjectRetro/Themes/ThemeEngine/ThemeTokens.swift",
    "ProjectRetro/Themes/ThemeEngine/ThemeManifest.swift",
    "ProjectRetro/Themes/ThemeEngine/ThemeCatalog.swift",
    "ProjectRetro/Themes/ThemeEngine/Theme+SwiftUI.swift",
    "ProjectRetro/Themes/LayoutEngine/HomeLayout.swift",
    "ProjectRetro/Themes/LayoutEngine/LayoutCatalog.swift",
    "ProjectRetro/Features/Home/HomeView.swift",
    "ProjectRetro/Features/Home/GameTileView.swift",
    "ProjectRetro/Features/Home/GameArtworkView.swift",
    "ProjectRetro/Features/Home/WidgetCard.swift",
    "ProjectRetro/Features/Library/LibraryView.swift",
    "ProjectRetro/Features/Library/GameDetailView.swift",
    "ProjectRetro/Features/Settings/SettingsView.swift",
    "ProjectRetro/Features/Discover/DiscoverPlaceholderView.swift",
    "ProjectRetro/Features/Music/MusicPlaceholderView.swift",
    "ProjectRetro/Resources/Assets.xcassets/Contents.json",
    "ProjectRetro/Resources/DefaultThemes/midnight.json",
    "ProjectRetro/Resources/DefaultThemes/paper.json",
    "ProjectRetro/Resources/README.md",
    "ProjectRetro/Resources/DefaultSources/README.md",
    "ProjectRetro/Resources/DefaultThemes/README.md",
    "ProjectRetro/Tests/UnitTests/LibraryImportTests.swift",
    "ProjectRetro/Tests/UnitTests/LayoutCatalogTests.swift",
    "ProjectRetro/Tests/UnitTests/SettingsTests.swift",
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

PROTOCOL_FILES = {
    "ProjectRetro/Emulation/CoreAPI/EmulatorCoreRuntime.swift",
    "ProjectRetro/Emulation/CoreAPI/EmulatorAdapter.swift",
    "ProjectRetro/Emulation/CoreManager/CoreManager.swift",
    "ProjectRetro/Emulation/SaveStates/SaveStateStore.swift",
    "ProjectRetro/Sources/SourceAPI/GameSource.swift",
    "ProjectRetro/Sources/SourceAPI/DownloadableGameSource.swift",
    "ProjectRetro/Sources/SourceAPI/SourceManager.swift",
}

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


def require_contains(errors: list[str], relative: str, needle: str) -> None:
    path = ROOT / relative
    if not path.is_file():
        return
    if needle not in path.read_text(encoding="utf-8"):
        fail(errors, f"{relative} does not contain expected text: {needle!r}")


def check_brace_balance(errors: list[str]) -> None:
    for path in sorted(SOURCE.rglob("*.swift")):
        text = path.read_text(encoding="utf-8")
        # Simple balance check is enough for structural verification. It is not
        # a parser and does not understand strings or comments.
        if text.count("{") != text.count("}"):
            fail(errors, f"unbalanced braces in {path.relative_to(ROOT)}")
        if text.count("(") != text.count(")"):
            fail(errors, f"unbalanced parentheses in {path.relative_to(ROOT)}")


def check_design_lock(errors: list[str]) -> None:
    design = ROOT / "design.md"
    if not design.is_file():
        fail(errors, "missing design.md")
        return
    text = design.read_text(encoding="utf-8")
    for needle in [
        "Genre: Loud",
        "Pass 1",
        "Pass 2",
        "4.5:1",
        "## 8. Required states",
        "Empty",
        "Error",
        "Win",
    ]:
        if needle not in text:
            fail(errors, f"design.md missing required section/text: {needle!r}")


def check_ui_entry_points(errors: list[str]) -> None:
    require_contains(errors, "ProjectRetro/App/ProjectRetroApp.swift", "@main")
    require_contains(errors, "ProjectRetro/App/RootView.swift", "struct RootView")
    require_contains(errors, "ProjectRetro/Features/Home/HomeView.swift", "struct HomeView")
    require_contains(errors, "ProjectRetro/Features/Library/LibraryView.swift", "struct LibraryView")
    require_contains(errors, "ProjectRetro/Features/Library/GameDetailView.swift", "struct GameDetailView")
    require_contains(errors, "ProjectRetro/Features/Settings/SettingsView.swift", "struct SettingsView")
    require_contains(errors, "ProjectRetro/Core/Stores/LibraryStore.swift", "func importGame")
    require_contains(errors, "ProjectRetro/Core/Stores/LibraryStore.swift", "sha256")
    require_contains(errors, "ProjectRetro/Core/Models/Game.swift", "caseArtworkURL")
    require_contains(errors, "ProjectRetro/Core/Downloads/DownloadManager.swift", "public final class DownloadManager")
    require_contains(errors, "ProjectRetro/Core/Downloads/DownloadManager.swift", "var jobs: [Download]")
    require_contains(errors, "ProjectRetro/Core/Downloads/DownloadManager.swift", "func enqueue(")
    require_contains(errors, "ProjectRetro/Features/Settings/SettingsView.swift", "replaceGames(SampleLibrary.games)")


def check_theme_json(errors: list[str]) -> None:
    for name in ("midnight", "paper"):
        path = ROOT / f"ProjectRetro/Resources/DefaultThemes/{name}.json"
        if not path.is_file():
            fail(errors, f"missing theme manifest: {name}.json")
            continue
        try:
            payload = json.loads(path.read_text(encoding="utf-8"))
        except json.JSONDecodeError:
            fail(errors, f"invalid JSON theme manifest: {name}.json")
            continue
        for key in ("id", "name", "accentColor", "backgroundColor"):
            if key not in payload:
                fail(errors, f"{name}.json missing {key}")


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
        keyword = "protocol" if relative in PROTOCOL_FILES else "struct"
        if f"{keyword} {declaration}" not in text:
            fail(errors, f"{relative} does not declare `{keyword} {declaration}`")

    check_brace_balance(errors)
    check_design_lock(errors)
    check_ui_entry_points(errors)
    check_theme_json(errors)

    for pattern in FORBIDDEN_ARTIFACT_PATTERNS:
        for path in ROOT.rglob(pattern):
            if ".git" in path.parts:
                continue
            fail(errors, f"build/emulator artifact present: {path.relative_to(ROOT)}")

    swift_files = sorted(SOURCE.rglob("*.swift"))
    print(f"checked files: {len(REQUIRED_FILES)} required")
    print(f"swift source files: {len(swift_files)}")
    print(f"models declared: {len(MODELS)}")
    print(f"protocols declared: {len(PROTOCOLS)}")
    print("design lock: design.md")
    print("ui entry points: ProjectRetroApp, RootView, Home, Library, Details, Settings")

    if errors:
        print("\nFAILED:")
        for error in errors:
            print(f"  - {error}")
        return 1

    print("\nOK: prototype structure verified; design locked; no build artifacts present.")
    return 0


if __name__ == "__main__":
    sys.exit(main())