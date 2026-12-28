// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import Carbon
import Foundation

enum PaletteShortcut: Hashable {
    case mode(CommandPaletteMode)
    case topHit(Int)
    case nextGroup, previousGroup, nextResult, previousResult
    case togglePreview, quickLook, reveal, alternate, setMark, removeMark, applicationActions
}

enum OverviewShortcut: Hashable, CaseIterable {
    case nextDisplay, previousDisplay, nextSelection, previousSelection, closeSelection
}

extension ActionCatalog {
    static func appendLocalShortcutBindings(_ specs: inout [ActionSpec]) {
        let command = UInt32(cmdKey)
        let control = UInt32(controlKey)
        let shift = UInt32(shiftKey)
        let mark = UInt32(controlKey | optionKey | shiftKey)
        for (index, mode) in CommandPaletteMode.allCases.enumerated() {
            appendPalette(.mode(mode), "mode.\(mode.rawValue)", key: Int(digitCodes[index]), modifiers: command)
        }
        for (index, code) in digitCodes.prefix(UnifiedSearch.topHitLimit).enumerated() {
            appendPalette(.topHit(index), "topHit.\(index + 1)", key: Int(code), modifiers: command)
        }
        appendPalette(.nextGroup, "nextGroup", key: kVK_Tab)
        appendPalette(.previousGroup, "previousGroup", key: kVK_Tab, modifiers: shift)
        appendPalette(.nextResult, "nextResult", key: kVK_ANSI_N, modifiers: control)
        appendPalette(.previousResult, "previousResult", key: kVK_ANSI_P, modifiers: control)
        appendPalette(.togglePreview, "togglePreview", key: kVK_ANSI_Y, modifiers: command)
        appendPalette(.quickLook, "quickLook", key: kVK_Space)
        appendPalette(.reveal, "reveal", key: kVK_ANSI_R, modifiers: command)
        appendPalette(.applicationActions, "applicationActions", key: kVK_ANSI_K, modifiers: command)
        appendPalette(.alternate, "alternate", key: kVK_Return, modifiers: shift)
        appendPalette(.setMark, "setMark", key: kVK_ANSI_M, modifiers: mark)
        appendPalette(.removeMark, "removeMark", key: kVK_ANSI_R, modifiers: mark)
        appendOverview(.nextDisplay, "nextDisplay", key: kVK_Tab, modifiers: control)
        appendOverview(.previousDisplay, "previousDisplay", key: kVK_Tab, modifiers: control | shift)
        appendOverview(.nextSelection, "nextSelection", key: kVK_Tab)
        appendOverview(.previousSelection, "previousSelection", key: kVK_Tab, modifiers: shift)
        appendOverview(.closeSelection, "closeSelection", key: kVK_ANSI_W, modifiers: command)

        func appendPalette(_ shortcut: PaletteShortcut, _ id: String, key: Int, modifiers: UInt32 = 0) {
            specs.append(action(
                id: "palette.\(id)", command: .paletteShortcut(shortcut), category: .commandPalette,
                binding: KeyBinding(keyCode: UInt32(key), modifiers: modifiers)
            ))
        }
        func appendOverview(_ shortcut: OverviewShortcut, _ id: String, key: Int, modifiers: UInt32 = 0) {
            specs.append(action(
                id: "overview.\(id)", command: .overviewShortcut(shortcut), category: .overview,
                binding: KeyBinding(keyCode: UInt32(key), modifiers: modifiers)
            ))
        }
    }
}

extension PaletteShortcut {
    var title: String {
        switch self {
        case let .mode(mode): String(ui: "Switch to \(mode.localizedDisplayName) mode")
        case let .topHit(index): String(ui: "Open top hit \(index + 1)")
        case .nextGroup: String(ui: "Next mode or section")
        case .previousGroup: String(ui: "Previous mode or section")
        case .nextResult: String(ui: "Next result")
        case .previousResult: String(ui: "Previous result")
        case .togglePreview: String(ui: "Toggle file preview")
        case .quickLook: String(ui: "Quick Look")
        case .reveal: String(ui: "Reveal in Finder")
        case .applicationActions: String(ui: "Application Actions")
        case .alternate: String(ui: "Alternate action")
        case .setMark: String(ui: "Set window mark")
        case .removeMark: String(ui: "Remove window mark")
        }
    }
}

extension OverviewShortcut {
    var title: String {
        switch self {
        case .nextDisplay: String(ui: "Next display")
        case .previousDisplay: String(ui: "Previous display")
        case .nextSelection: String(ui: "Next selection")
        case .previousSelection: String(ui: "Previous selection")
        case .closeSelection: String(ui: "Close selected window")
        }
    }
}
