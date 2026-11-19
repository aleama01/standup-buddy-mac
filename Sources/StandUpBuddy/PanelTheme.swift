import AppKit
import SwiftUI

/// How the buddy panel's card is drawn.
enum PanelTheme: String, CaseIterable, Identifiable {
    case frosted, liquidGlass, clearGlass

    var id: String { rawValue }

    var name: String {
        switch self {
        case .frosted: "Frosted"
        case .liquidGlass: "Liquid Glass"
        case .clearGlass: "Clear Glass"
        }
    }

    var usesGlass: Bool { self != .frosted }

    /// Liquid Glass needs macOS 26.
    static var isGlassAvailable: Bool {
        if #available(macOS 26, *) { true } else { false }
    }

    /// The theme to actually draw, falling back to frosted where glass isn't available.
    static func resolved(_ rawValue: String) -> PanelTheme {
        let theme = PanelTheme(rawValue: rawValue) ?? .frosted
        return theme.usesGlass && !isGlassAvailable ? .frosted : theme
    }
}

enum GlassTint: String, CaseIterable, Identifiable {
    case none, orange, blue, green, pink, purple

    var id: String { rawValue }

    var name: String { rawValue.capitalized }

    var color: Color? {
        switch self {
        case .none: nil
        case .orange: .orange
        case .blue: .blue
        case .green: .green
        case .pink: .pink
        case .purple: .purple
        }
    }
}

extension EnvironmentValues {
    @Entry var panelTheme: PanelTheme = .frosted
}

extension View {
    /// The card background for the buddy panel: frosted material, or Liquid Glass on macOS 26.
    /// Pass `behindWindow` when the card fills a transparent window, so the glass (and its tint)
    /// is drawn by AppKit over the desktop rather than over in-window content.
    func panelBackground(_ theme: PanelTheme, tint: GlassTint, cornerRadius: CGFloat = 20, behindWindow: Bool = false) -> some View {
        modifier(PanelBackground(theme: theme, tint: tint, cornerRadius: cornerRadius, behindWindow: behindWindow))
    }

    /// The main action button, matching the panel theme.
    @ViewBuilder func prominentButton(_ theme: PanelTheme) -> some View {
        if #available(macOS 26, *), theme.usesGlass {
            buttonStyle(.glassProminent)
        } else {
            buttonStyle(.borderedProminent)
        }
    }

    /// A secondary button, matching the panel theme.
    @ViewBuilder func secondaryButton(_ theme: PanelTheme) -> some View {
        if #available(macOS 26, *), theme.usesGlass {
            buttonStyle(.glass)
        } else {
            self
        }
    }
}

private struct PanelBackground: ViewModifier {
    let theme: PanelTheme
    let tint: GlassTint
    let cornerRadius: CGFloat
    let behindWindow: Bool

    func body(content: Content) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        if #available(macOS 26, *), theme.usesGlass, behindWindow {
            content
                .background(WindowGlass(theme: theme, tint: tint, cornerRadius: cornerRadius))
                .environment(\.panelTheme, theme)
        } else if #available(macOS 26, *), theme.usesGlass {
            let base: Glass = theme == .clearGlass ? .clear : .regular
            content
                .glassEffect(base.tint(tint.color?.opacity(0.35)), in: shape)
                .environment(\.panelTheme, theme)
        } else {
            content
                .background(.regularMaterial, in: shape)
                .overlay(shape.strokeBorder(.white.opacity(0.15)))
                .environment(\.panelTheme, .frosted)
        }
    }
}

/// AppKit's glass view, which samples what's behind the window and supports a real tint.
@available(macOS 26, *)
private struct WindowGlass: NSViewRepresentable {
    let theme: PanelTheme
    let tint: GlassTint
    let cornerRadius: CGFloat

    func makeNSView(context: Context) -> NSGlassEffectView {
        let view = NSGlassEffectView()
        view.contentView = NSView()
        return view
    }

    func updateNSView(_ view: NSGlassEffectView, context: Context) {
        view.style = theme == .clearGlass ? .clear : .regular
        view.cornerRadius = cornerRadius
        view.tintColor = tint.color.map { NSColor($0).withAlphaComponent(0.85) }
    }
}
