// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import Foundation

extension LayoutType {
    var localizedDisplayName: String {
        switch self {
        case .defaultLayout: String(ui: "Default")
        case .niri: String(ui: "Niri (Scrolling)")
        case .dwindle: String(ui: "Dwindle (BSP)")
        }
    }
}

extension WindowRuleLayoutAction {
    var localizedDisplayName: String {
        switch self {
        case .auto: String(ui: "Automatic")
        case .tile: String(ui: "Tile")
        case .float: String(ui: "Float")
        }
    }
}

extension SingleWindowFit.Mode {
    var localizedDisplayName: String {
        switch self {
        case .fill: String(ui: "Full Screen")
        case .widthPercent: String(ui: "Width %")
        case .custom: String(ui: "Custom (W:H)")
        case .containerPrimarySpan: String(ui: "Container Primary Span")
        }
    }
}

extension CenterFocusedColumn {
    var localizedDisplayName: String {
        switch self {
        case .never: String(ui: "Never")
        case .always: String(ui: "Always")
        case .onOverflow: String(ui: "On Overflow")
        }
    }
}

extension DwindleGroupDrag {
    var localizedDisplayName: String {
        switch self {
        case .group: String(ui: "Move Whole Group")
        case .window: String(ui: "Move Dragged Window")
        }
    }
}

extension TrackpadScrollStyle {
    var localizedDisplayName: String {
        switch self {
        case .snap: String(ui: "Snap to Columns")
        case .momentum: String(ui: "Momentum")
        }
    }
}

extension ScrollModifierKey {
    var localizedDisplayName: String {
        switch self {
        case .optionShift: "Option+Shift (⌥⇧)"
        case .controlShift: "Control+Shift (⌃⇧)"
        case .commandShift: "Command+Shift (⌘⇧)"
        case .controlOptionShift: "Control+Option+Shift (⌃⌥⇧)"
        case .optionCommandShift: "Option+Command+Shift (⌥⌘⇧)"
        case .controlCommandShift: "Control+Command+Shift (⌃⌘⇧)"
        case .controlOptionCommandShift: "Control+Option+Command+Shift (⌃⌥⌘⇧)"
        }
    }
}

extension QuakeTerminalPosition {
    var localizedDisplayName: String {
        switch self {
        case .top: String(ui: "Top")
        case .bottom: String(ui: "Bottom")
        case .left: String(ui: "Left")
        case .right: String(ui: "Right")
        case .center: String(ui: "Center")
        }
    }
}

extension QuakeTerminalMonitorMode {
    var localizedDisplayName: String {
        switch self {
        case .mouseCursor: String(ui: "Mouse Cursor's Monitor")
        case .focusedWindow: String(ui: "Focused Window's Monitor")
        case .mainMonitor: String(ui: "Main Monitor")
        }
    }
}

extension QuakeTerminalBackgroundEffect {
    var localizedDisplayName: String {
        switch self {
        case .standardBlur: String(ui: "Standard Blur")
        case .glassRegular: String(ui: "Regular Glass")
        case .glassClear: String(ui: "Clear Glass")
        }
    }
}

extension FocusLockModifier {
    var localizedDisplayName: String {
        displayName
    }
}

extension ModifierChord {
    var localizedDisplayName: String {
        displayName
    }
}
