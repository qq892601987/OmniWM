// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import SwiftUI

enum SettingsSection: String, CaseIterable, Identifiable {
    case general, appearance, appTheming, styles, menuBar, network
    case workspaces, layouts, monitors, appRules, overview, windowSwitcher
    case hotkeys, mouseTrackpad, commandPalette, launcher, quakeTerminal, diagnostics, advanced

    var id: String {
        rawValue
    }

    var displayName: String {
        presentation.title
    }

    var icon: String {
        presentation.icon
    }

    var subtitle: String {
        presentation.subtitle
    }

    private struct Presentation {
        let title: String
        let icon: String
        let subtitle: String

        init(_ title: String, _ icon: String, _ subtitle: String) {
            self.title = title
            self.icon = icon
            self.subtitle = subtitle
        }
    }

    private var presentation: Presentation {
        switch self {
        case .general:
            Presentation(
                String(ui: "General"),
                "gearshape",
                String(ui: "Startup and updates.")
            )
        case .appearance:
            Presentation(
                String(ui: "Appearance"),
                "paintpalette",
                String(ui: "Choose how OmniWM looks and moves.")
            )
        case .appTheming:
            Presentation(
                String(ui: "App Theming"),
                "paintbrush.pointed",
                String(ui: "Apps update the moment OmniWM’s palette or macOS light and dark changes.")
            )
        case .styles:
            Presentation(
                String(ui: "Styles & Widgets"),
                "square.grid.2x2",
                String(ui: "Choose a style, then arrange its bar, island and drawers, and adjust its look.")
            )
        case .menuBar:
            Presentation(
                String(ui: "Menu Bar"),
                "menubar.arrow.up.rectangle",
                String(ui: "Manage OmniWM’s status item and hidden menu-bar apps.")
            )
        case .network:
            Presentation(
                String(ui: "Network & Permissions"),
                "network.badge.shield.half.filled",
                String(ui: "Review what OmniShell widgets, native programs, and built-in services can reach.")
            )
        case .workspaces:
            Presentation(
                String(ui: "Workspaces"),
                "rectangle.3.group",
                String(ui: "Organize workspaces and choose their layouts and home displays.")
            )
        case .layouts:
            Presentation(
                String(ui: "Layouts"),
                "rectangle.split.3x1",
                String(ui: "Tune window spacing, scrolling columns, and split layouts.")
            )
        case .monitors:
            Presentation(
                String(ui: "Displays"),
                "display.2",
                String(ui: "Set display arrangement, routing, and cross-display behavior.")
            )
        case .appRules:
            Presentation(
                String(ui: "App Rules"),
                "app.badge.checkmark",
                String(ui: "Choose how particular apps and windows are managed.")
            )
        case .overview:
            Presentation(
                String(ui: "Overview"),
                "rectangle.grid.2x2",
                String(ui: "Customize the workspace overview and its controls.")
            )
        case .windowSwitcher:
            Presentation(
                String(ui: "Window Switcher"),
                "rectangle.stack",
                String(ui: "Hold a shortcut to cycle through window previews.")
            )
        case .hotkeys:
            Presentation(
                String(ui: "Keyboard Shortcuts"),
                "keyboard",
                String(ui: "Find commands and assign keyboard or mouse shortcuts.")
            )
        case .mouseTrackpad:
            Presentation(
                String(ui: "Mouse & Trackpad"),
                "computermouse",
                String(ui: "Configure gestures, window manipulation, and pointer focus.")
            )
        case .commandPalette:
            Presentation(
                String(ui: "Command Palette"),
                "magnifyingglass",
                String(ui: "Choose how the palette searches windows, apps, commands, and files.")
            )
        case .launcher:
            Presentation(
                String(ui: "Launcher"), "square.grid.2x2",
                String(ui: "Launch apps, CLI tools, saved commands, and scripts.")
            )
        case .quakeTerminal:
            Presentation(
                String(ui: "Quake Terminal"),
                "terminal",
                String(ui: "Configure your drop-down terminal’s placement and appearance.")
            )
        case .diagnostics:
            Presentation(
                String(ui: "Troubleshooting"),
                "stethoscope",
                String(ui: "Check app health and record a problem or performance capture.")
            )
        case .advanced:
            Presentation(
                String(ui: "Advanced"),
                "slider.horizontal.3",
                String(ui: "Configuration files, scripting, and command-line tools.")
            )
        }
    }
}

enum SettingsSectionGroup: String, CaseIterable, Identifiable {
    case app, desktop, windows, input, tools, support
    var id: String {
        rawValue
    }

    var displayName: String {
        switch self {
        case .app: String(ui: "App")
        case .desktop: String(ui: "Desktop")
        case .windows: String(ui: "Windows")
        case .input: String(ui: "Input")
        case .tools: String(ui: "Tools")
        case .support: String(ui: "Support")
        }
    }

    var sections: [SettingsSection] {
        switch self {
        case .app: [.general, .appearance, .appTheming]
        case .desktop: [.styles, .menuBar, .network]
        case .windows: [.workspaces, .layouts, .monitors, .appRules, .overview, .windowSwitcher]
        case .input: [.hotkeys, .mouseTrackpad]
        case .tools: [.commandPalette, .launcher, .quakeTerminal]
        case .support: [.diagnostics, .advanced]
        }
    }
}
