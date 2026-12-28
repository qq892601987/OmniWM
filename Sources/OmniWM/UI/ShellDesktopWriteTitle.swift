// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import SwiftUI

enum ShellDesktopWriteTitle {
    @MainActor
    static func title(_ target: ShellSettingsWriteQueue.Target, editor: ShellDesktopEditor) -> String {
        let key = target.path.last ?? ""
        var parts = [editor.configuration.styleTitle(target.profile)]
        if let monitor = editor.monitors.first(where: { $0.id == target.monitor }) {
            parts.append(monitor.name)
        }
        if target.path.first == "widgets", target.path.count > 2 {
            let widget = target.path[1]
            parts.append(ShellBarLayout.title(of: widget))
            if let option = editor.schema(for: widget)?.options[key] {
                parts.append(option.title)
            } else {
                parts.append(ShellWidgetSettingsModel.title(key))
            }
        } else if target.path.first == "island", target.path.count > 2 {
            let id = target.path[1]
            parts.append(editor.componentTitle(id))
            parts.append(option(editor.componentDescriptor(id)?.options[key], fallback: key))
        } else if target.path.first == "island-root" {
            parts.append(String(ui: "Island"))
            parts.append(option(editor.islandRootOptions[key], fallback: key))
        } else if target.path.first == "drawer", target.path.count > 2 {
            parts.append(ShellBarLayout.title(of: target.path[1]))
            parts.append(drawerSetting(key))
        } else {
            parts.append(setting(key))
        }
        return parts.joined(separator: " · ")
    }

    private static func option(_ option: ShellComponentOption?, fallback: String) -> String {
        option?.title ?? ShellWidgetSettingsModel.title(fallback)
    }

    static func setting(_ key: String) -> String {
        switch key {
        case "position": String(ui: "Position")
        case "fullWidth": String(ui: "Full Width")
        case "fullWidthIgnoresDock": String(ui: "Ignore Side Dock")
        case "windowLevel": String(ui: "Window Level")
        case "xOffset": String(ui: "X Offset")
        case "yOffset": String(ui: "Y Offset")
        case "reserveLayoutSpace": String(ui: "Reserve Space for Workspace Bar")
        case "fullWidthNotchMode": String(ui: "Notch Mode")
        case "notchMode": String(ui: "Notch Mode")
        case "transparentBackground": String(ui: "Transparent Background")
        case "solidBlackBackground": String(ui: "Solid Black Background")
        case "showItemBackgrounds": String(ui: "Show Item Backgrounds")
        case "showAccentHighlights": String(ui: "Show Accent Highlights")
        case "enabled": String(ui: "Enable Workspace Bar")
        case "showLabels": String(ui: "Show Workspace Labels")
        case "showFloatingWindows": String(ui: "Show Floating Windows")
        case "deduplicateAppIcons": String(ui: "Deduplicate App Icons")
        case "hideEmptyWorkspaces": String(ui: "Hide Empty Workspaces")
        case "autoHide": String(ui: "Automatically hide and show the workspace bar")
        case "height": String(ui: "Bar Thickness")
        case "backgroundOpacity": String(ui: "Background Opacity")
        case "inactiveIconOpacity": String(ui: "Inactive Icon Opacity")
        case "notchActiveZoneWidth": String(ui: "Active Zone Width")
        case "fillLeftOfNotchWidth": String(ui: "Fill Width")
        case "notificationBadgeRefreshIntervalSeconds": String(ui: "Refresh Interval")
        case "autoHideRevealDelayMilliseconds": String(ui: "Auto-Hide Reveal Delay")
        case "edgeReveal": String(ui: "Reveal at Screen Edge")
        case "autoHideHideDelayMilliseconds": String(ui: "Auto-Hide Hide Delay")
        case "revealHoldMilliseconds": String(ui: "Reveal Hold Delay")
        case "values": String(ui: "Background Effect")
        case "fps": String(ui: "Frame Rate")
        default: ShellWidgetSettingsModel.title(key)
        }
    }

    private static func drawerSetting(_ key: String) -> String {
        switch key {
        case "reach": String(ui: "Hover Area Depth")
        case "width": String(ui: "Hover Area Length")
        default: setting(key)
        }
    }
}
