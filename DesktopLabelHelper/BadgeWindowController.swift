import AppKit
import Combine
import SwiftUI

@MainActor
final class BadgeViewModel: ObservableObject {
    @Published var state: BadgeState = .loading
}

@MainActor
final class BadgeWindowController: NSObject, NSWindowDelegate {
    var onWindowMoved: ((CGPoint) -> Void)?

    private let window: DesktopLabelBadgeWindow
    private let defaultSize = CGSize(width: 288, height: 96)
    private let defaultInset = NSEdgeInsets(top: 24, left: 0, bottom: 0, right: 24)

    init(viewModel: BadgeViewModel) {
        self.window = DesktopLabelBadgeWindow(
            contentRect: NSRect(origin: .zero, size: defaultSize),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        super.init()

        let hostingView = NSHostingView(rootView: BadgeView(viewModel: viewModel))
        hostingView.frame = NSRect(origin: .zero, size: defaultSize)
        window.contentView = hostingView
        window.delegate = self
    }

    func show() {
        window.orderFrontRegardless()
    }

    func hide() {
        window.orderOut(nil)
    }

    func positionWindow(on screen: NSScreen, storedOrigin: CGPoint?) {
        let visibleFrame = screen.visibleFrame
        let origin = clampedOrigin(
            proposedOrigin: storedOrigin ?? defaultOrigin(in: visibleFrame),
            visibleFrame: visibleFrame
        )

        window.setFrameOrigin(origin)
    }

    func windowDidMove(_ notification: Notification) {
        onWindowMoved?(window.frame.origin)
    }

    private func defaultOrigin(in visibleFrame: CGRect) -> CGPoint {
        CGPoint(
            x: visibleFrame.maxX - defaultSize.width - defaultInset.right,
            y: visibleFrame.maxY - defaultSize.height - defaultInset.top
        )
    }

    private func clampedOrigin(proposedOrigin: CGPoint, visibleFrame: CGRect) -> CGPoint {
        let minX = visibleFrame.minX
        let maxX = visibleFrame.maxX - defaultSize.width
        let minY = visibleFrame.minY
        let maxY = visibleFrame.maxY - defaultSize.height

        return CGPoint(
            x: min(max(proposedOrigin.x, minX), maxX),
            y: min(max(proposedOrigin.y, minY), maxY)
        )
    }
}

final class DesktopLabelBadgeWindow: NSWindow {
    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }

    override init(
        contentRect: NSRect,
        styleMask style: NSWindow.StyleMask,
        backing backingStoreType: NSWindow.BackingStoreType,
        defer flag: Bool
    ) {
        super.init(
            contentRect: contentRect,
            styleMask: style,
            backing: backingStoreType,
            defer: flag
        )

        level = NSWindow.Level(rawValue: NSWindow.Level.floating.rawValue + 1)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        hidesOnDeactivate = false
        ignoresMouseEvents = false
        isMovableByWindowBackground = true
        isRestorable = false
        collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle, .fullScreenAuxiliary]
    }
}
