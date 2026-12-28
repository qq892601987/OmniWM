// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import AppKit

extension StatusBarController {
    nonisolated static func keyboardModeTitle(_ kind: KeyboardModeKind, name: String? = nil) -> String? {
        switch kind {
        case .normal: nil
        case .paused: String(ui: "Paused")
        case .prefix: String(ui: "Prefix")
        case .window: String(ui: "Window Mode")
        case .named: name ?? String(ui: "Key Mode")
        }
    }

    static func keyboardModeColor(_ kind: KeyboardModeKind) -> NSColor {
        kind == .paused ? .systemOrange : .systemGreen
    }

    static func keyboardModeStatusImage(_ kind: KeyboardModeKind, name: String? = nil) -> NSImage? {
        let symbol = switch kind {
        case .paused: "pause.circle.fill"
        case .window: "interface.window"
        case .normal,
             .prefix,
             .named: "keyboard"
        }
        let image = NSImage(systemSymbolName: symbol, accessibilityDescription: keyboardModeTitle(kind, name: name))?
            .withSymbolConfiguration(NSImage.SymbolConfiguration(paletteColors: [keyboardModeColor(kind)]))
        image?.isTemplate = false
        return image
    }

    static func keyboardModeToolTip(_ kind: KeyboardModeKind, name: String? = nil) -> String? {
        switch kind {
        case .normal: nil
        case .paused: String(ui: "OmniWM shortcuts are paused.")
        case .prefix: String(ui: "Prefix: the next key runs an OmniWM command. Escape cancels.")
        case .window: String(ui: "Window mode: keys run OmniWM commands until you press Escape.")
        case .named: String(
                ui: "\(name ?? String(ui: "Key")) mode: its keys run their commands until you press Escape."
            )
        }
    }
}
