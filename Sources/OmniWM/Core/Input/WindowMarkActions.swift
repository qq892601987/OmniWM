// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import Foundation

extension WindowMarkHotkeyAction {
    func actionDisplayName() -> String {
        switch self {
        case .set: String(ui: "Set Mark on Focused Window")
        case .remove: String(ui: "Remove Mark from Focused Window")
        }
    }
}
