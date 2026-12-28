// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import Foundation

struct ShellWorldClockEntry: Codable, Equatable, Identifiable {
    var id: UUID = .init()
    var label: String
    var zone: String

    enum CodingKeys: String, CodingKey {
        case label, zone
    }
}

enum ShellWidgetSettingsModel {
    static func fields(widget: String, config: ShellConfig) -> [String: ShellServiceValue] {
        guard let bytes = config.widgetSettings[widget] else { return [:] }
        return (try? ShellServiceValue.decode(bytes).fields) ?? [:]
    }

    static func values(widget: String, config: ShellConfig) -> [String: ShellComponentValue] {
        fields(widget: widget, config: config).compactMapValues { value in
            if case let .object(fields) = value, fields.isEmpty { return .strings([]) }
            return value.componentValue
        }
    }

    static func clocks(config: ShellConfig) -> [ShellWorldClockEntry] {
        let entries = fields(widget: "world-clock", config: config)["zones"]?.values ?? []
        let clocks = entries.compactMap { value -> ShellWorldClockEntry? in
            guard let fields = value.fields, let label = fields["label"]?.string,
                  let zone = fields["zone"]?.string else { return nil }
            return ShellWorldClockEntry(label: label, zone: zone)
        }
        return clocks.isEmpty ? [
            ShellWorldClockEntry(label: "London", zone: "Europe/London"),
            ShellWorldClockEntry(label: "Tokyo", zone: "Asia/Tokyo")
        ] : clocks
    }

    static func validClocks(_ clocks: [ShellWorldClockEntry]) -> Bool {
        !clocks.isEmpty && clocks.count <= 64 && clocks.allSatisfy {
            !$0.label.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                && $0.label.count <= 128 && TimeZone(identifier: $0.zone) != nil
        }
    }

    static func title(_ value: String, for option: String? = nil) -> String {
        if option == "clickMode", let mode = StatusItemClickMode(rawValue: value) {
            return mode == .menu ? "OmniWM" : String(ui: "Native")
        }
        return titles[value] ?? ShellBarLayout.widgetTitle(value)
    }

    private static let titles: [String: String] = [
        "icon_and_text": String(ui: "Icon and Title"),
        "icon_only": String(ui: "Icon Only"),
        "text_only": String(ui: "Title Only"),
        "themed": String(ui: "Themed Icon and Readout"),
        "mirror": String(ui: "Live Menu-Bar Capture"),
        "native": String(ui: "App Popover / Click"),
        "meters": String(ui: "Meters"),
        "gauge": String(ui: "Gauges"),
        "graph": String(ui: "Graphs"),
        "beside": String(ui: "Beside Icon"),
        "inside": String(ui: "Inside Icon"),
        "off": String(ui: "Off"),
        "none": String(ui: "Off"),
        "auto": String(ui: "Automatic"),
        "main": String(ui: "Main"),
        "side": String(ui: "Side"),
        "expanded": String(ui: "Expanded Only"),
        "toggle": String(ui: "Toggle Expansion"),
        "expand": String(ui: "Expand"),
        "collapse": String(ui: "Collapse"),
        "settings": String(ui: "Settings"),
        "next": String(ui: "Next Widget"),
        "previous": String(ui: "Previous Widget"),
        "pills": String(ui: "Pills"),
        "underline": String(ui: "Underline"),
        "dots": String(ui: "Dots"),
        "numbers": String(ui: "Numbers"),
        "minimal": String(ui: "Minimal"),
        "solid": String(ui: "Solid"),
        "translucent": String(ui: "Translucent"),
        "up": String(ui: "Up"),
        "down": String(ui: "Down"),
        "left": String(ui: "Left"),
        "right": String(ui: "Right"),
        "both": String(ui: "Both"),
        "pointer": String(ui: "Pointer"),
        "scroll": String(ui: "Scroll"),
        "overview": String(ui: "Overview"),
        "audio": String(ui: "Audio"),
        "media": String(ui: "Media"),
        "calendar": String(ui: "Calendar"),
        "weather": String(ui: "Weather"),
        "system": String(ui: "System"),
        "commands": String(ui: "Commands"),
        "windows": String(ui: "Windows"),
        "menu": String(ui: "Menu"),
        "clipboard": String(ui: "Clipboard"),
        "applications": String(ui: "Applications"),
        "files": String(ui: "Files"),
        "loaded": String(ui: "Loaded"),
        "loading": String(ui: "Loading"),
        "failed": String(ui: "Failed"),
        "fallback": String(ui: "Using built-in fallback")
    ]

    static func description(_ widget: String) -> String {
        switch ShellSlotID.base(widget) {
        case "workspaces": String(ui: "Workspaces, app icons, and window navigation.")
        case "active-window": String(ui: "The focused app and window title.")
        case "clock": String(ui: "Local time and an optional date.")
        case "world-clock": String(ui: "Time in the places you choose.")
        case "stats",
             "system-stats": String(ui: "CPU, memory, and system activity.")
        case "volume": String(ui: "Volume, audio devices, and per-app levels.")
        case "weather": String(ui: "Current weather and the forecast for your location.")
        case "media": String(ui: "Now Playing and playback controls.")
        case "calendar": String(ui: "Upcoming events and your calendar.")
        case "privacy": String(ui: "Camera, microphone, recording, and location in use.")
        case "control-center": String(ui: "Audio, media, calendar, weather, and system controls.")
        case "battery",
             "battery-details": String(ui: "Battery charge and power information.")
        case "launcher": String(ui: "Open the command palette.")
        case "apple-menu": String(ui: "Native Apple menu commands and privacy indicators.")
        case "app-menu": String(ui: "Menus for the focused app.")
        case "scratchpads": String(ui: "Your scratchpad windows.")
        case "wifi-networks": String(ui: "Wi-Fi status and nearby networks you can join.")
        case "status-item": String(ui: "Pin any macOS menu-bar app icon or live readout to the bar.")
        case "hidden-bar",
             "hidden-bar-menu": String(ui: "Show the menu-bar items you have hidden.")
        default: String(ui: "A widget from the selected style or your shell folder.")
        }
    }

    static func region(id: String, values: [String: ShellComponentValue]) -> String {
        guard case let .strings(regions)? = values["regions"] else { return "auto" }
        let prefix = id + ":"
        return regions.first { $0.hasPrefix(prefix) }.map { String($0.dropFirst(prefix.count)) } ?? "auto"
    }

    static func regions(
        id: String, placement: String, components: [ShellComponentInstance], values: [String: ShellComponentValue]
    ) -> ShellComponentValue {
        .strings(components.compactMap { component in
            let region = component.id == id ? placement : region(id: component.id, values: values)
            return region == "auto" ? nil : component.id + ":" + region
        })
    }

    static func rgba(_ value: String) -> SIMD4<Double>? {
        guard value.hasPrefix("#"), value.count == 7 || value.count == 9,
              let integer = UInt64(value.dropFirst(), radix: 16) else { return nil }
        let bits = value.count == 7 ? integer << 8 | 255 : integer
        return SIMD4(
            Double((bits >> 24) & 255) / 255,
            Double((bits >> 16) & 255) / 255,
            Double((bits >> 8) & 255) / 255,
            Double(bits & 255) / 255
        )
    }
}
