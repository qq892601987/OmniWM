// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

enum QuakeTerminalMonitorMode: String, CaseIterable, Codable {
    case mouseCursor
    case focusedWindow
    case mainMonitor

    var displayName: String {
        switch self {
        case .mouseCursor: String(ui: "Mouse Cursor's Monitor")
        case .focusedWindow: String(ui: "Focused Window's Monitor")
        case .mainMonitor: String(ui: "Main Monitor")
        }
    }
}
