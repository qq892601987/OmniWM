// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import SwiftUI

extension StatusMenuItem {
    var title: String {
        switch self {
        case .hiddenIcons: String(ui: "Show Hidden Icons")
        case .settings: String(ui: "Settings")
        case .appRules: String(ui: "App Rules")
        case .openShellFolder: String(ui: "Open Shell Folder")
        case .community: String(ui: "Community")
        case .checkForUpdates: String(ui: "Check for Updates...")
        case .advanced: String(ui: "Advanced")
        case .diagnostics: String(ui: "Diagnostics")
        case .helpLinks: String(ui: "Help & Links")
        case .sponsors: String(ui: "Omni Sponsors")
        }
    }

    var icon: String {
        switch self {
        case .hiddenIcons: "eye"
        case .settings: "gearshape"
        case .appRules: "slider.horizontal.3"
        case .openShellFolder: "folder"
        case .community: "storefront"
        case .checkForUpdates: "arrow.down.circle"
        case .advanced: "slider.horizontal.3"
        case .diagnostics: "stethoscope"
        case .helpLinks: "questionmark.circle"
        case .sponsors: "sparkles"
        }
    }
}
