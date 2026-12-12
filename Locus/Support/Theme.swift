import SwiftUI

/// LocaRoute visual tokens.
///
/// `LocusTheme` remains as a compatibility alias while the older screens are
/// migrated to the new design system. Keeping the alias avoids touching map,
/// engine, and setup files in one risky change.
enum LocaTheme {
    static let ink = Color(red: 8 / 255, green: 12 / 255, blue: 17 / 255)
    static let surface = Color(red: 17 / 255, green: 24 / 255, blue: 32 / 255)
    static let surfaceRaised = Color(red: 24 / 255, green: 34 / 255, blue: 44 / 255)

    static let route = Color(red: 53 / 255, green: 214 / 255, blue: 196 / 255)
    static let signal = Color(red: 214 / 255, green: 255 / 255, blue: 95 / 255)
    static let alert = Color(red: 255 / 255, green: 107 / 255, blue: 94 / 255)
    static let muted = Color(red: 154 / 255, green: 167 / 255, blue: 180 / 255)

    static let panelStroke = Color.white.opacity(0.10)
    static let routeGradient = LinearGradient(
        colors: [route, signal],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let mapVignette = LinearGradient(
        colors: [ink.opacity(0), ink.opacity(0.62)],
        startPoint: .center,
        endPoint: .bottom
    )

    // Compatibility names used by the existing map, setup, and settings UI.
    static let accent = route
    static let accentSecondary = signal
    static let danger = alert
    static let statusGood = route
    static let statusWarn = signal
    static let statusBad = alert
}

typealias LocusTheme = LocaTheme

enum LocusGlassStyle {
    case regular
    case clear
    case interactive
}

typealias LocaGlassStyle = LocusGlassStyle

/// Liquid Glass on iOS 26+; material fallback earlier.
struct LocusGlassModifier<S: Shape>: ViewModifier {
    var style: LocusGlassStyle
    var shape: S
    var tint: Color?

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .glassEffect(glass, in: shape)
                // Glass draws outside the layout bounds; expand hit-testing to match.
                .contentShape(shape)
        } else {
            content
                .background {
                    shape.fill(.ultraThinMaterial)
                    if let tint {
                        shape.fill(tint.opacity(0.55))
                    }
                }
                .overlay(shape.stroke(LocaTheme.panelStroke, lineWidth: 1))
                .contentShape(shape)
        }
    }

    @available(iOS 26.0, *)
    private var glass: Glass {
        var g: Glass = style == .clear ? .clear : .regular
        if style == .interactive { g = g.interactive() }
        if let tint { g = g.tint(tint) }
        return g
    }
}

extension View {
    func locusGlass<S: Shape>(
        _ style: LocusGlassStyle = .regular,
        tint: Color? = nil,
        in shape: S
    ) -> some View {
        modifier(LocusGlassModifier(style: style, shape: shape, tint: tint))
    }

    func locusGlass(_ style: LocusGlassStyle = .regular, tint: Color? = nil) -> some View {
        locusGlass(style, tint: tint, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    /// New-name entry point. The old spelling stays available during migration.
    func locaGlass<S: Shape>(
        _ style: LocaGlassStyle = .regular,
        tint: Color? = nil,
        in shape: S
    ) -> some View {
        locusGlass(style, tint: tint, in: shape)
    }

    func locaGlass(_ style: LocaGlassStyle = .regular, tint: Color? = nil) -> some View {
        locusGlass(style, tint: tint)
    }
}
