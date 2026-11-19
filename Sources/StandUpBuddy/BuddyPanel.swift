import AppKit
import Combine
import SwiftUI

/// Borderless floating panel that can take clicks without activating the app.
final class BuddyPanel: NSPanel {
    override var canBecomeKey: Bool { true }
}

/// Shows the buddy in the bottom-right corner while the engine has an overlay, hides it otherwise.
@MainActor
final class BuddyPanelController {
    private let panel: BuddyPanel
    private var cancellables: Set<AnyCancellable> = []
    private let margin: CGFloat = 20
    /// The panel is fading out. Showing it again cancels the fade instead of being ignored.
    private var isHiding = false

    init(engine: SessionEngine) {
        panel = BuddyPanel(
            contentRect: NSRect(x: 0, y: 0, width: 340, height: 200),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: true)
        panel.isFloatingPanel = true
        panel.level = .floating
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.hidesOnDeactivate = false
        panel.becomesKeyOnlyIfNeeded = true

        let hosting = NSHostingController(rootView: BuddyRootView().environmentObject(engine))
        hosting.sizingOptions = [.preferredContentSize]
        panel.contentViewController = hosting

        NotificationCenter.default.publisher(for: NSWindow.didResizeNotification, object: panel)
            .sink { [weak self] _ in self?.reposition() }
            .store(in: &cancellables)

        engine.$overlay
            .removeDuplicates()
            .receive(on: RunLoop.main)
            .sink { [weak self] overlay in
                if overlay == nil { self?.hide() } else { self?.show() }
            }
            .store(in: &cancellables)
    }

    private func show() {
        guard !panel.isVisible || isHiding else { return }
        isHiding = false
        if !panel.isVisible {
            reposition()
            panel.alphaValue = 0
            panel.orderFrontRegardless()
        }
        NSAnimationContext.runAnimationGroup { ctx in
            ctx.duration = 0.25
            panel.animator().alphaValue = 1
        }
    }

    private func hide() {
        guard panel.isVisible, !isHiding else { return }
        isHiding = true
        NSAnimationContext.runAnimationGroup({ ctx in
            ctx.duration = 0.2
            panel.animator().alphaValue = 0
        }, completionHandler: { [weak self] in
            MainActor.assumeIsolated {
                // Skip if show() was called during the fade.
                guard let self, self.isHiding else { return }
                self.isHiding = false
                self.panel.orderOut(nil)
            }
        })
    }

    /// Keep the panel pinned to the bottom-right of the screen the mouse is on.
    private func reposition() {
        let mouse = NSEvent.mouseLocation
        guard let screen = NSScreen.screens.first(where: { NSMouseInRect(mouse, $0.frame, false) }) ?? NSScreen.main
        else { return }
        let visible = screen.visibleFrame
        let size = panel.frame.size
        panel.setFrameOrigin(NSPoint(x: visible.maxX - size.width - margin, y: visible.minY + margin))
    }
}
