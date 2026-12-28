// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import Foundation
import OmniWMAutomation
import OmniWMIPC

extension IPCCommandPaletteMode {
    func actionDisplayName() -> String {
        switch self {
        case .windows: String(ui: "Command Palette: Windows")
        case .menu: String(ui: "Command Palette: Menu")
        case .clipboard: String(ui: "Command Palette: Clipboard")
        case .commands: String(ui: "Command Palette: Commands")
        case .applications: String(ui: "Command Palette: Launcher")
        case .files: String(ui: "Command Palette: Files")
        }
    }

    func actionSpec() -> ActionSpec {
        let keywords: [String] = switch self {
        case .windows: ["palette", "windows", "switch"]
        case .menu: ["palette", "menu"]
        case .clipboard: ["palette", "clipboard", "history", "paste"]
        case .commands: ["palette", "commands"]
        case .applications: ["palette", "applications", "apps", "launcher"]
        case .files: ["palette", "files", "search"]
        }
        return ActionCatalog.action(
            id: "openCommandPalette." + rawValue,
            command: .openCommandPaletteMode(self),
            category: .focus,
            binding: .unassigned,
            keywords: keywords
        )
    }
}
