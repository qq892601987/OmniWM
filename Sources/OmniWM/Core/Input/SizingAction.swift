// SPDX-License-Identifier: GPL-2.0-only
// Copyright (C) 2026 OmniNull — https://github.com/OmniNull/OmniWM

import Foundation
import OmniWMAutomation
import OmniWMIPC

enum SizingAction: Equatable, Hashable {
    case cycleSizeForward
    case cycleSizeBackward
    case cycleWindowPrimarySpanForward
    case cycleWindowPrimarySpanBackward
    case cycleWindowSecondarySpanForward
    case cycleWindowSecondarySpanBackward
    case toggleContainerFullPrimarySpan
    case expandContainerToAvailablePrimarySpan
    case resetWindowSecondarySpan
    case resizeContainerPrimarySpan(grow: Bool)
    case resizeWindowPrimarySpan(grow: Bool)
    case resizeWindowSecondarySpan(grow: Bool)
    case setContainerPrimarySpan(NiriSizeChange)
    case setWindowPrimarySpan(NiriSizeChange)
    case setWindowSecondarySpan(NiriSizeChange)
    case balanceSizes
    case setVisibleContainers(Int)
    case setCenterFocusedColumn(CenterFocusedColumn)
    case undo
    case redo
}

extension SizingAction {
    func actionDisplayName() -> String {
        switch self {
        case .cycleSizeForward: String(ui: "Cycle Size Forward")
        case .cycleSizeBackward: String(ui: "Cycle Size Backward")
        case .cycleWindowPrimarySpanForward: String(ui: "Cycle Window Primary Span Forward")
        case .cycleWindowPrimarySpanBackward: String(ui: "Cycle Window Primary Span Backward")
        case .cycleWindowSecondarySpanForward: String(ui: "Cycle Window Secondary Span Forward")
        case .cycleWindowSecondarySpanBackward: String(ui: "Cycle Window Secondary Span Backward")
        case .balanceSizes: String(ui: "Balance Sizes")
        case let .setVisibleContainers(count): Self.visibleContainersTitle(count)
        case let .setCenterFocusedColumn(mode): Self.centerFocusedColumnTitle(mode)
        case .undo: String(ui: "Undo")
        case .redo: String(ui: "Redo")
        case .toggleContainerFullPrimarySpan,
             .expandContainerToAvailablePrimarySpan,
             .resetWindowSecondarySpan,
             .resizeContainerPrimarySpan,
             .resizeWindowPrimarySpan,
             .resizeWindowSecondarySpan,
             .setContainerPrimarySpan,
             .setWindowPrimarySpan,
             .setWindowSecondarySpan:
            spanTitle()
        }
    }

    private static func visibleContainersTitle(_ count: Int) -> String {
        guard count > 0 else {
            return String(ui: "Set Visible Containers to Off")
        }
        return String(ui: "Set Visible Containers to \(count)")
    }

    private static func centerFocusedColumnTitle(_ mode: CenterFocusedColumn) -> String {
        switch mode {
        case .never: String(ui: "Center Focused Column: Never")
        case .always: String(ui: "Center Focused Column: Always")
        case .onOverflow: String(ui: "Center Focused Column: On Overflow")
        }
    }

    private func spanTitle() -> String {
        switch self {
        case .toggleContainerFullPrimarySpan: String(ui: "Toggle Container Full Primary Span")
        case .expandContainerToAvailablePrimarySpan: String(ui: "Expand Container to Available Primary Span")
        case .resetWindowSecondarySpan: String(ui: "Reset Window Secondary Span")
        case .setContainerPrimarySpan: String(ui: "Set Container Primary Span")
        case .setWindowPrimarySpan: String(ui: "Set Window Primary Span")
        case .setWindowSecondarySpan: String(ui: "Set Window Secondary Span")
        case .resizeContainerPrimarySpan,
             .resizeWindowPrimarySpan,
             .resizeWindowSecondarySpan:
            resizeTitle()
        case .cycleSizeForward,
             .cycleSizeBackward,
             .cycleWindowPrimarySpanForward,
             .cycleWindowPrimarySpanBackward,
             .cycleWindowSecondarySpanForward,
             .cycleWindowSecondarySpanBackward,
             .balanceSizes,
             .setVisibleContainers,
             .setCenterFocusedColumn,
             .undo,
             .redo:
            actionDisplayName()
        }
    }

    private func resizeTitle() -> String {
        switch self {
        case .resizeContainerPrimarySpan(grow: true): String(ui: "Grow Container Primary Span")
        case .resizeContainerPrimarySpan(grow: false): String(ui: "Shrink Container Primary Span")
        case .resizeWindowPrimarySpan(grow: true): String(ui: "Grow Window Primary Span")
        case .resizeWindowPrimarySpan(grow: false): String(ui: "Shrink Window Primary Span")
        case .resizeWindowSecondarySpan(grow: true): String(ui: "Grow Window Secondary Span")
        case .resizeWindowSecondarySpan(grow: false): String(ui: "Shrink Window Secondary Span")
        case .cycleSizeForward,
             .cycleSizeBackward,
             .cycleWindowPrimarySpanForward,
             .cycleWindowPrimarySpanBackward,
             .cycleWindowSecondarySpanForward,
             .cycleWindowSecondarySpanBackward,
             .toggleContainerFullPrimarySpan,
             .expandContainerToAvailablePrimarySpan,
             .resetWindowSecondarySpan,
             .setContainerPrimarySpan,
             .setWindowPrimarySpan,
             .setWindowSecondarySpan,
             .balanceSizes,
             .setVisibleContainers,
             .setCenterFocusedColumn,
             .undo,
             .redo:
            spanTitle()
        }
    }

    func ipcCommandName() -> IPCCommandName? {
        switch self {
        case .resizeContainerPrimarySpan,
             .resizeWindowPrimarySpan,
             .resizeWindowSecondarySpan,
             .undo,
             .redo:
            nil
        case .cycleSizeForward:
            .sizing(.cycleSizeForward)
        case .cycleSizeBackward:
            .sizing(.cycleSizeBackward)
        case .cycleWindowPrimarySpanForward:
            .sizing(.cycleWindowPrimarySpanForward)
        case .cycleWindowPrimarySpanBackward:
            .sizing(.cycleWindowPrimarySpanBackward)
        case .cycleWindowSecondarySpanForward:
            .sizing(.cycleWindowSecondarySpanForward)
        case .cycleWindowSecondarySpanBackward:
            .sizing(.cycleWindowSecondarySpanBackward)
        case .toggleContainerFullPrimarySpan:
            .sizing(.toggleContainerFullPrimarySpan)
        case .expandContainerToAvailablePrimarySpan:
            .sizing(.expandContainerToAvailablePrimarySpan)
        case .resetWindowSecondarySpan:
            .sizing(.resetWindowSecondarySpan)
        case .setContainerPrimarySpan:
            .sizing(.setContainerPrimarySpan)
        case .setWindowPrimarySpan:
            .sizing(.setWindowPrimarySpan)
        case .setWindowSecondarySpan:
            .sizing(.setWindowSecondarySpan)
        case .balanceSizes:
            .dwindle(.balanceSizes)
        case .setVisibleContainers:
            .sizing(.setVisibleContainers)
        case .setCenterFocusedColumn(.never):
            .sizing(.setCenterFocusedColumnNever)
        case .setCenterFocusedColumn(.always):
            .sizing(.setCenterFocusedColumnAlways)
        case .setCenterFocusedColumn(.onOverflow):
            .sizing(.setCenterFocusedColumnOnOverflow)
        }
    }

    var compatibility: LayoutCompatibility {
        switch self {
        case .cycleSizeForward,
             .cycleSizeBackward,
             .balanceSizes,
             .setVisibleContainers,
             .setCenterFocusedColumn,
             .undo,
             .redo:
            .shared
        case .cycleWindowPrimarySpanForward,
             .cycleWindowPrimarySpanBackward,
             .cycleWindowSecondarySpanForward,
             .cycleWindowSecondarySpanBackward,
             .toggleContainerFullPrimarySpan,
             .expandContainerToAvailablePrimarySpan,
             .resetWindowSecondarySpan,
             .resizeContainerPrimarySpan,
             .resizeWindowPrimarySpan,
             .resizeWindowSecondarySpan,
             .setContainerPrimarySpan,
             .setWindowPrimarySpan,
             .setWindowSecondarySpan:
            .niri
        }
    }
}
