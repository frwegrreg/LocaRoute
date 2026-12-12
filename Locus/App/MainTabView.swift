import SwiftUI

struct MainTabView: View {
    @StateObject private var router = AppRouter()

    var body: some View {
        TabView(selection: $router.selectedTab) {
            RootView()
                .tag(LocaTab.map)
                .tabItem {
                    Label("Map", systemImage: "map.fill")
                }

            RoutesTabView()
                .tag(LocaTab.routes)
                .tabItem {
                    Label("Routes", systemImage: "point.topleft.down.to.point.bottomright.curvepath")
                }

            PlacesView(embedded: true)
                .tag(LocaTab.saved)
                .tabItem {
                    Label("Saved", systemImage: "bookmark.fill")
                }

            SettingsView(embedded: true)
                .tag(LocaTab.settings)
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .tint(LocaTheme.route)
        .environmentObject(router)
    }
}

struct RoutesTabView: View {
    @EnvironmentObject private var router: AppRouter
    @EnvironmentObject private var session: SpoofSession
    @EnvironmentObject private var pairing: PairingStore

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    hero
                    planCard
                    modeCard
                    toolsCard
                    liveCard
                }
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, 32)
            }
            .background(LocaPageBackground())
            .navigationTitle("Routes")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 10) {
            LocaSectionLabel(text: "Route engine")
            Text("Plan the move.\nKeep the place.")
                .font(.system(.largeTitle, design: .rounded).weight(.bold))
                .foregroundStyle(.primary)
            Text("Build a road route, draw a path, or follow a GPX track. Playback uses the same location engine as Teleport.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 4)
    }

    private var planCard: some View {
        Button {
            router.openRoutePlanner()
        } label: {
            HStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(LocaTheme.route.opacity(0.16))
                        .frame(width: 56, height: 56)
                    Image(systemName: "point.topleft.down.to.point.bottomright.curvepath")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(LocaTheme.route)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Open route planner")
                        .font(.headline)
                        .foregroundStyle(.primary)
                    Text("Choose start and end, then build on roads.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer(minLength: 8)

                Image(systemName: "arrow.up.right")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(.black)
                    .frame(width: 32, height: 32)
                    .background(LocaTheme.signal, in: Circle())
            }
            .locaCard(padding: 16, cornerRadius: 24)
        }
        .buttonStyle(.plain)
    }

    private var modeCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                LocaSectionLabel(text: "Travel speed")
                Spacer()
                Text(session.travelMode.title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(LocaTheme.route)
            }

            HStack(spacing: 8) {
                ForEach(TravelMode.allCases) { mode in
                    Button {
                        session.travelMode = mode
                    } label: {
                        VStack(spacing: 6) {
                            Image(systemName: mode.icon)
                                .font(.body.weight(.semibold))
                            Text(mode.title)
                                .font(.caption2.weight(.semibold))
                        }
                        .foregroundStyle(session.travelMode == mode ? Color.black : Color.primary)
                        .frame(maxWidth: .infinity)
                        .frame(height: 58)
                        .background(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(session.travelMode == mode ? LocaTheme.route : Color.primary.opacity(0.07))
                        )
                        .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }

            Text("Speed affects joystick movement and route playback. Teleport stays instant.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .locaCard()
    }

    private var toolsCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            LocaSectionLabel(text: "Tools")

            toolRow(
                icon: "road.lanes",
                title: "Road route",
                detail: "Apple Maps roads and footpaths for the selected mode."
            )
            toolRow(
                icon: "pencil.tip",
                title: "Draw on map",
                detail: "Sketch a path, then use it as the route."
            )
            toolRow(
                icon: "square.and.arrow.down",
                title: "GPX import and export",
                detail: "Bring a track in, or take the current route out."
            )

            Button {
                router.showMap()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "map")
                    Text("Open map")
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(LocaTheme.route)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(LocaTheme.route.opacity(0.10), in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .locaCard()
    }

    @ViewBuilder
    private var liveCard: some View {
        if session.isSpoofing, let simulated = session.simulated {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Circle()
                        .fill(LocaTheme.route)
                        .frame(width: 8, height: 8)
                    Text("Live location")
                        .font(.subheadline.weight(.bold))
                    Spacer()
                    Text(String(format: "%.4f, %.4f", simulated.latitude, simulated.longitude))
                        .font(.caption.monospaced())
                        .foregroundStyle(.secondary)
                }

                LocaActionButton(
                    title: "Return to real location",
                    icon: "arrow.uturn.backward",
                    role: .danger
                ) {
                    session.stop(pairing: pairing)
                }
            }
            .locaCard()
        }
    }

    private func toolRow(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(LocaTheme.route)
                .frame(width: 30, height: 30)
                .background(LocaTheme.route.opacity(0.10), in: RoundedRectangle(cornerRadius: 9, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                Text(detail)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}
