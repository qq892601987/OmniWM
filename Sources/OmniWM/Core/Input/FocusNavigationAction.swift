// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import Foundation
import OmniWMAutomation
import OmniWMIPC

enum FocusNavigationAction: Equatable, Hashable {
    case previous
    case downOrLeft
    case upOrRight
    case windowInColumn(Int)
    case windowTop
    case windowBottom
    case windowDownOrTop
    case windowUpOrBottom
    case windowOrWorkspaceDown
    case windowOrWorkspaceUp
    case columnFirst
    case columnLast
    case column(Int)
    case alignColumn(ColumnAlignment)
    case centerVisibleColumns
}

extension FocusNavigationAction {
    func actionDisplayName() -> String {
        switch self {
        case .previous: String(ui: "Focus Previously Focused Window")
        case .downOrLeft: String(ui: "Traverse Backward")
        case .upOrRight: String(ui: "Traverse Forward")
        case .columnFirst: String(ui: "Focus First Column")
        case .columnLast: String(ui: "Focus Last Column")
        case let .column(idx): String(ui: "Focus Column \(idx + 1)")
        case .alignColumn(.left): String(ui: "Align Focused Column Left")
        case .alignColumn(.center): String(ui: "Center Focused Column")
        case .alignColumn(.right): String(ui: "Align Focused Column Right")
        case .centerVisibleColumns: String(ui: "Center Visible Columns")
        case .windowInColumn,
             .windowTop,
             .windowBottom,
             .windowDownOrTop,
             .windowUpOrBottom,
             .windowOrWorkspaceDown,
             .windowOrWorkspaceUp:
            windowTitle()
        }
    }

    private func windowTitle() -> String {
        switch self {
        case let .windowInColumn(idx): String(ui: "Focus Window \(idx) in Column")
        case .windowTop: String(ui: "Focus First Window in Column")
        case .windowBottom: String(ui: "Focus Last Window in Column")
        case .windowDownOrTop: String(ui: "Focus Next Window (Wrap)")
        case .windowUpOrBottom: String(ui: "Focus Previous Window (Wrap)")
        case .windowOrWorkspaceDown: String(ui: "Focus Window or Workspace Down")
        case .windowOrWorkspaceUp: String(ui: "Focus Window or Workspace Up")
        case .previous,
             .downOrLeft,
             .upOrRight,
             .columnFirst,
             .columnLast,
             .column,
             .alignColumn,
             .centerVisibleColumns:
            actionDisplayName()
        }
    }

    func ipcCommandName() -> IPCCommandName? {
        switch self {
        case .previous:
            .focus(.previous)
        case .downOrLeft:
            .focus(.downOrLeft)
        case .upOrRight:
            .focus(.upOrRight)
        case .windowInColumn:
            .focus(.windowInColumn)
        case .windowTop:
            .focus(.windowTop)
        case .windowBottom:
            .focus(.windowBottom)
        case .windowDownOrTop:
            .focus(.windowDownOrTop)
        case .windowUpOrBottom:
            .focus(.windowUpOrBottom)
        case .windowOrWorkspaceDown:
            .focus(.windowOrWorkspaceDown)
        case .windowOrWorkspaceUp:
            .focus(.windowOrWorkspaceUp)
        case .column:
            .focus(.column)
        case .columnFirst:
            .focus(.columnFirst)
        case .columnLast:
            .focus(.columnLast)
        case .alignColumn(.left):
            .focus(.alignColumnLeft)
        case .alignColumn(.center):
            .focus(.alignColumnCenter)
        case .alignColumn(.right):
            .focus(.alignColumnRight)
        case .centerVisibleColumns:
            .focus(.centerVisibleColumns)
        }
    }

    var compatibility: LayoutCompatibility {
        switch self {
        case .previous,
             .windowDownOrTop,
             .windowUpOrBottom:
            .shared
        case .downOrLeft,
             .upOrRight,
             .windowInColumn,
             .windowTop,
             .windowBottom,
             .windowOrWorkspaceDown,
             .windowOrWorkspaceUp,
             .columnFirst,
             .columnLast,
             .column,
             .alignColumn,
             .centerVisibleColumns:
            .niri
        }
    }
}
