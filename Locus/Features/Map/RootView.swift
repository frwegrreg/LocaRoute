import SwiftUI
import NetworkExtension

struct RootView: View {
    @EnvironmentObject private var session: SpoofSession
    @EnvironmentObject private var pairing: PairingStore
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        // Bottom chrome is a sibling overlay aligned to the bottom. Keeping it
        // outside the map's layout bounds preserves MapProxy.convert accuracy.
        ZStack(alignment: .bottom) {
            MapHomeView()

            DestinationDock()
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
        }
        .alert("LocaRoute", isPresented: Binding(
            get: { session.lastError != nil },
            set: { if !$0 { session.lastError = nil } }
        )) {
            Button("OK", role: .cancel) { session.lastError = nil }
        } message: {
            Text(session.lastError ?? "")
        }
        .task(id: scenePhase) {
            guard scenePhase == .active else { return }
            // LocalDevVPN may take a moment to finish connecting before it
            // returns to this app. Retry briefly while LocaRoute is foregrounded.
            for _ in 0..<30 {
                if session.resumePendingTeleportIfTunnelReady(pairing: pairing) { return }
                guard session.hasPendingTeleport else { return }
                try? await Task.sleep(nanoseconds: 500_000_000)
            }
            if session.hasPendingTeleport {
                session.cancelPendingTeleport()
                session.lastError = "LocalDevVPN did not become ready. Check its connection, then tap Teleport again. Fresh tunnel startup may still require Wi-Fi on this iOS setup."
            }
        }
    }
}

struct StatusBarView: View {
    @EnvironmentObject private var session: SpoofSession
    @Environment(\.scenePhase) private var scenePhase

    @State private var tunnelConnected = LocalDevVPN.isConnected

    private enum Display {
        case notSpoofing
        case connectVPN
        case status(String)
    }

    private var display: Display {
        switch session.status {
        case .idle:
            return tunnelConnected ? .notSpoofing : .connectVPN
        case .connecting:
            return .status("Connecting…")
        case .active:
            return .status("Live")
        case .reconnecting:
            return .status("Reconnecting…")
        case .dropped(let reason):
            return .status(reason.isEmpty ? "Live stopped" : "Live stopped — \(reason)")
        }
    }

    private var color: Color {
        switch display {
        case .notSpoofing:
            return Color.primary.opacity(0.55)
        case .connectVPN:
            return LocaTheme.statusWarn
        case .status:
            switch session.status {
            case .active: return LocaTheme.statusGood
            case .connecting, .reconnecting: return LocaTheme.statusWarn
            case .dropped: return LocaTheme.statusBad
            case .idle: return Color.primary.opacity(0.55)
            }
        }
    }

    private var title: String {
        switch display {
        case .notSpoofing: return "Live off"
        case .connectVPN: return "Connect LocalDevVPN"
        case .status(let text): return text
        }
    }

    var body: some View {
        Group {
            if case .connectVPN = display {
                Button(action: LocalDevVPN.openOrInstall) {
                    statusContent
                }
                .buttonStyle(.plain)
            } else {
                statusContent
            }
        }
        .onAppear { refreshTunnel() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { refreshTunnel() }
        }
        .onChange(of: session.status) { _, _ in
            refreshTunnel()
        }
        .onReceive(NotificationCenter.default.publisher(for: .NEVPNStatusDidChange)) { _ in
            // LocalDevVPN connection changes show up here even though we don’t own the VPN.
            refreshTunnel()
        }
        .task(id: scenePhase) {
            guard scenePhase == .active else { return }
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 2_000_000_000)
                refreshTunnel()
            }
        }
    }

    private var statusContent: some View {
        HStack(spacing: 10) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
                .shadow(color: color.opacity(0.7), radius: 4)

            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
                .lineLimit(1)

            Spacer(minLength: 8)

            if case .connectVPN = display {
                Image(systemName: "lock.shield.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(LocaTheme.route)
            } else if case .active = session.status, let sim = session.simulated {
                Text(String(format: "%.4f, %.4f", sim.latitude, sim.longitude))
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .locaGlass(.clear, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func refreshTunnel() {
        tunnelConnected = LocalDevVPN.isConnected
    }
}

/// Destination-first bottom card. Replaces the old multi-row mode tray while
/// keeping every action reachable: teleport, stop, joystick, and search.
struct DestinationDock: View {
    @EnvironmentObject private var session: SpoofSession
    @EnvironmentObject private var pairing: PairingStore

    private let dockShape = RoundedRectangle(cornerRadius: 28, style: .continuous)

    private var pinName: String? {
        guard let pin = session.pin else { return nil }
        let matches: (SavedPlace) -> Bool = { place in
            abs(place.latitude - pin.latitude) < 0.00001 &&
            abs(place.longitude - pin.longitude) < 0.00001
        }
        return session.favorites.first(where: matches)?.name
            ?? session.recents.first(where: matches)?.name
    }

    var body: some View {
        VStack(spacing: 12) {
            if session.joystickActive {
                JoystickPad { vector in
                    session.updateJoystick(vector: vector)
                }
                .frame(width: 148, height: 148)
                .frame(maxWidth: .infinity, alignment: .trailing)
            }

            VStack(spacing: 12) {
                if session.hasPendingTeleport {
                    pendingRow
                } else {
                    destinationHeader
                    actionRow
                }
            }
            .padding(14)
            .locaGlass(.regular, in: dockShape)
            // Whole dock absorbs taps so near-misses don't fall through to the map.
            .contentShape(dockShape)
        }
    }

    @ViewBuilder
    private var destinationHeader: some View {
        if let pin = session.pin {
            HStack(spacing: 12) {
                Image(systemName: "mappin.and.ellipse")
                    .font(.body.weight(.semibold))
                    .foregroundStyle(LocaTheme.signal)
                    .frame(width: 38, height: 38)
                    .background(LocaTheme.signal.opacity(0.14), in: Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text(pinName ?? "Dropped pin")
                        .font(.subheadline.weight(.bold))
                        .lineLimit(1)
                    Text(String(format: "%.5f, %.5f", pin.latitude, pin.longitude))
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                Spacer(minLength: 4)

                Button {
                    withAnimation(.easeOut(duration: 0.18)) {
                        session.pin = nil
                    }
                } label: {
                    Image(systemName: "xmark")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                        .frame(width: 32, height: 32)
                        .background(Color.primary.opacity(0.08), in: Circle())
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear destination")
            }
        } else if session.isSpoofing, let sim = session.simulated {
            HStack(spacing: 12) {
                Circle()
                    .fill(LocaTheme.route)
                    .frame(width: 9, height: 9)
                    .shadow(color: LocaTheme.route.opacity(0.8), radius: 5)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Live location")
                        .font(.subheadline.weight(.bold))
                    Text(String(format: "%.5f, %.5f", sim.latitude, sim.longitude))
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 0)
            }
        } else {
            HStack(spacing: 12) {
                Image(systemName: "location.north.circle.fill")
                    .font(.title3)
                    .foregroundStyle(LocaTheme.route)

                VStack(alignment: .leading, spacing: 2) {
                    Text("Where to?")
                        .font(.headline)
                    Text("Search a place or tap the map.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 0)
            }
        }
    }

    @ViewBuilder
    private var actionRow: some View {
        HStack(spacing: 8) {
            joystickButton

            if session.isSpoofing {
                if let pin = session.pin {
                    LocaActionButton(
                        title: "Move here",
                        icon: "location.fill",
                        isLoading: session.isBusy
                    ) {
                        session.teleport(to: pin, pairing: pairing)
                    }
                }

                returnButton
            } else if let pin = session.pin {
                LocaActionButton(
                    title: "Teleport here",
                    icon: "location.fill",
                    isLoading: session.isBusy
                ) {
                    session.teleport(to: pin, pairing: pairing)
                }
            } else {
                LocaActionButton(
                    title: "Choose a destination",
                    icon: "magnifyingglass",
                    role: .secondary
                ) {
                    NotificationCenter.default.post(name: .locaFocusSearch, object: nil)
                }
            }
        }
    }

    private var joystickButton: some View {
        LocaIconButton(
            systemName: "dot.circle.and.hand.point.up.left.fill",
            accessibilityLabel: session.joystickActive ? "Stop joystick" : "Start joystick",
            active: session.joystickActive
        ) {
            if session.joystickActive {
                session.stopJoystick()
            } else {
                session.startJoystick(pairing: pairing)
            }
        }
    }

    private var returnButton: some View {
        Button {
            session.stop(pairing: pairing)
        } label: {
            Image(systemName: "arrow.uturn.backward")
                .font(.body.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 46, height: 46)
                .background(LocaTheme.alert, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .disabled(session.isBusy)
        .opacity(session.isBusy ? 0.45 : 1)
        .accessibilityLabel("Return to real location")
    }

    private var pendingRow: some View {
        HStack(spacing: 12) {
            ProgressView()
                .tint(LocaTheme.route)

            VStack(alignment: .leading, spacing: 2) {
                Text("Waiting for LocalDevVPN")
                    .font(.subheadline.weight(.bold))
                Text("LocaRoute resumes when the tunnel is ready.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 4)

            Button("Cancel") {
                session.cancelPendingTeleport()
            }
            .font(.caption.weight(.bold))
            .foregroundStyle(LocaTheme.alert)
        }
    }
}
