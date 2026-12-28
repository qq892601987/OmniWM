// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import OmniWMIPC

extension StatusMenuModel {
    var keyboardModeKind: KeyboardModeKind {
        controller?.keyboardModeKind ?? .normal
    }

    var leaveKeyboardModeTitle: String? {
        switch keyboardModeKind {
        case .normal: nil
        case .paused: String(ui: "Resume Shortcuts")
        case .prefix: String(ui: "Cancel Prefix")
        case .window: String(ui: "Leave Window Mode")
        case .named: String(ui: "Leave \(controller?.keyboardModeName ?? String(ui: "Key")) Mode")
        }
    }

    func leaveKeyboardMode() {
        _ = controller?.performKeyboardModeCommand(.exit)
    }
}
