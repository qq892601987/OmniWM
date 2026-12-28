// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import OmniWMAutomation

extension IPCInactiveDimmingCommand {
    func actionDisplayName() -> String {
        switch self {
        case .toggle: String(ui: "Toggle Dim Inactive Windows")
        case let .set(enabled): enabled ? String(ui: "Turn On Dim Inactive Windows") :
            String(ui: "Turn Off Dim Inactive Windows")
        case .setDirection: String(ui: "Set Dim Inactive Windows Direction")
        case .setStrength: String(ui: "Set Dim Inactive Windows Strength")
        }
    }
}
