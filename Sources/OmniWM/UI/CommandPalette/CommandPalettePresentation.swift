// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import AppKit

enum CommandPalettePresentation {
    static let unavailableMenuStatusText =
        String(ui: "Open the palette while another app is frontmost to search its menus.")

    struct InlineHint: Equatable {
        let title: String
        let shortcut: String
    }

    static func menuModeAvailable(hasMenuFocusTarget: Bool) -> Bool {
        hasMenuFocusTarget
    }

    static func searchPlaceholder(for mode: CommandPaletteMode) -> String {
        switch mode {
        case .windows: String(ui: "Search windows...")
        case .menu: String(ui: "Search menu items...")
        case .clipboard: String(ui: "Search clipboard history...")
        case .commands: String(ui: "Search OmniWM commands...")
        case .applications: String(ui: "Search apps and saved entries...")
        case .files: String(ui: "Search files...")
        }
    }

    static func availableMenuStatusText(for appName: String?) -> String {
        String(ui: "Searching menus in \(appName ?? String(ui: "Current App"))")
    }

    static func modeHint(for mode: CommandPaletteMode, shortcuts: PresentationShortcuts = .defaults) -> InlineHint {
        InlineHint(title: mode.localizedDisplayName, shortcut: shortcuts.paletteLabel(for: .mode(mode)))
    }

    static func modeNavigationTarget(
        for shortcut: PaletteShortcut,
        currentMode: CommandPaletteMode,
        isMenuModeAvailable: @autoclosure () -> Bool,
        enabledModes: @autoclosure () -> [CommandPaletteMode] = CommandPaletteMode.allCases
    ) -> CommandPaletteMode? {
        if case let .mode(mode) = shortcut {
            return (mode != .menu || isMenuModeAvailable()) && enabledModes().contains(mode) ? mode : nil
        }
        guard shortcut == .nextGroup || shortcut == .previousGroup else { return nil }

        let modes = enabledModes()
        let menuAvailable = isMenuModeAvailable()
        guard currentMode != .menu || menuAvailable,
              let currentIndex = modes.firstIndex(of: currentMode)
        else {
            return modes.first { $0 != .menu || menuAvailable }
        }

        let offset = shortcut == .previousGroup ? -1 : 1
        let targetIndex = (currentIndex + offset + modes.count) % modes.count
        let target = modes[targetIndex]
        if target == .menu, !menuAvailable {
            return modes[(targetIndex + offset + modes.count) % modes.count]
        }
        return target
    }

    static func selectedWindowHint(
        isSummonRightAvailable: Bool, shortcuts: PresentationShortcuts = .defaults
    ) -> InlineHint? {
        guard isSummonRightAvailable else { return nil }
        let shortcut = shortcuts.paletteLabel(for: .alternate)
        guard !shortcut.isEmpty else { return nil }
        return InlineHint(title: String(ui: "Summon Right"), shortcut: shortcut)
    }

    static func allowsSummonRight(
        _ item: CommandPaletteWindowItem,
        isTiling: Bool,
        isCurrentWorkspaceEmpty: Bool
    ) -> Bool {
        !item.isAppHidden && (isCurrentWorkspaceEmpty || isTiling)
    }
}

extension CommandPaletteMode {
    var localizedDisplayName: String {
        switch self {
        case .windows: String(ui: "Windows")
        case .menu: String(ui: "Menu")
        case .clipboard: String(ui: "Clipboard")
        case .commands: String(ui: "Commands")
        case .applications: String(ui: "Launcher")
        case .files: String(ui: "Files")
        }
    }
}
