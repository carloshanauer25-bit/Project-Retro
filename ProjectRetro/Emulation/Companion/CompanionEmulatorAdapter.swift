import Foundation
import UIKit

/// Companion-app handoff for emulator frontends that support file documents.
///
/// Manic Emu and MeloNX are standalone apps. This adapter hands a user-owned
/// file to the installed app so it can import/launch it; it does not embed the
/// emulator or provide a runtime inside Project Retro. Availability and file
/// support still need device testing.
public struct CompanionEmulatorAdapter: EmulatorAdapter {
    public let identifier: String
    public let displayName: String
    public let supportedSystems: [String]
    public let requiresJIT: Bool

    public init(
        identifier: String,
        displayName: String,
        supportedSystems: [String],
        requiresJIT: Bool
    ) {
        self.identifier = identifier
        self.displayName = displayName
        self.supportedSystems = supportedSystems
        self.requiresJIT = requiresJIT
    }

    public func detectAvailability() async -> Bool {
        // File-UTI handoff cannot be checked with canOpenURL without declaring
        // the app's UTIs. Launch attempts are the source of truth.
        false
    }

    public func capabilities() async -> EmulatorLaunchCapabilities {
        EmulatorLaunchCapabilities(
            canDetectInstalled: false,
            supportsDirectLaunch: false,
            supportsDocumentHandoff: true,
            supportsShareExtension: false,
            supportsManualLaunch: true,
            requiresJIT: requiresJIT
        )
    }

    public func launch(_ target: EmulationTarget) async throws -> LaunchResult {
        let opened = await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
            Task { @MainActor in
                UIApplication.shared.open(target.fileURL) { success in
                    continuation.resume(returning: success)
                }
            }
        }
        return opened ? .launched(.documentHandoff) : .requiresManualLaunch
    }
}

public enum CompanionEmulator {
    public static let manicEmu = CompanionEmulatorAdapter(
        identifier: "manicemu",
        displayName: "Manic Emu",
        supportedSystems: [
            "nes", "snes", "gb", "gbc", "gba", "nds", "n64", "gc", "wii", "3ds",
            "ps1", "ps2", "psp", "mastersystem", "gamegear", "genesis", "sega-cd",
            "saturn", "dreamcast", "arcade", "msdos"
        ],
        requiresJIT: true
    )

    public static let meloNX = CompanionEmulatorAdapter(
        identifier: "melonx",
        displayName: "MeloNX",
        supportedSystems: ["switch"],
        requiresJIT: true
    )
}