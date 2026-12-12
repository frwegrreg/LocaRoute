import SwiftUI

enum LocaActionRole {
    case primary
    case secondary
    case danger

    var foreground: Color {
        switch self {
        case .primary: return .black
        case .secondary: return .primary
        case .danger: return .white
        }
    }

    var background: Color {
        switch self {
        case .primary: return LocaTheme.route
        case .secondary: return Color.primary.opacity(0.08)
        case .danger: return LocaTheme.alert
        }
    }
}

struct LocaActionButton: View {
    let title: String
    var icon: String?
    var role: LocaActionRole = .primary
    var isLoading = false
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView()
                        .tint(role.foreground)
                        .controlSize(.small)
                } else if let icon {
                    Image(systemName: icon)
                }
                Text(title)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .font(.subheadline.weight(.bold))
            .foregroundStyle(role.foreground)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 46)
            .padding(.horizontal, 16)
            .background(role.background, in: Capsule())
            .opacity(isEnabled ? 1 : 0.42)
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled || isLoading)
    }
}

struct LocaIconButton: View {
    let systemName: String
    let accessibilityLabel: String
    var active = false
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.body.weight(.semibold))
                .foregroundStyle(active ? Color.black : Color.primary)
                .frame(width: 44, height: 44)
                .background(active ? LocaTheme.signal : Color.primary.opacity(0.08), in: Circle())
                .overlay {
                    if !active {
                        Circle().stroke(Color.white.opacity(0.08), lineWidth: 1)
                    }
                }
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.4)
        .accessibilityLabel(accessibilityLabel)
    }
}

struct LocaCardModifier: ViewModifier {
    var padding: CGFloat
    var cornerRadius: CGFloat

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(LocaTheme.surface.opacity(0.92))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(LocaTheme.panelStroke, lineWidth: 1)
            )
    }
}

extension View {
    func locaCard(padding: CGFloat = 18, cornerRadius: CGFloat = 22) -> some View {
        modifier(LocaCardModifier(padding: padding, cornerRadius: cornerRadius))
    }
}

struct LocaPageBackground: View {
    var body: some View {
        ZStack {
            LocaTheme.ink
                .ignoresSafeArea()

            RadialGradient(
                colors: [LocaTheme.route.opacity(0.14), .clear],
                center: .topTrailing,
                startRadius: 30,
                endRadius: 460
            )
            .ignoresSafeArea()
        }
    }
}

struct LocaSectionLabel: View {
    let text: String

    var body: some View {
        Text(text.uppercased())
            .font(.caption2.weight(.bold))
            .tracking(1.4)
            .foregroundStyle(LocaTheme.muted)
    }
}
