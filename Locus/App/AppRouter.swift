import SwiftUI

enum LocaTab: Hashable {
    case map
    case routes
    case saved
    case settings
}

@MainActor
final class AppRouter: ObservableObject {
    @Published var selectedTab: LocaTab = .map
    @Published private(set) var routePlannerRequest = 0

    func openRoutePlanner() {
        selectedTab = .map
        routePlannerRequest += 1
        // Wait one run loop so the map tab is installed before the sheet opens.
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: .locaOpenRoutePlanner, object: nil)
        }
    }

    func showMap() {
        selectedTab = .map
    }
}

extension Notification.Name {
    static let locaOpenRoutePlanner = Notification.Name("locaOpenRoutePlanner")
    static let locaFocusSearch = Notification.Name("locaFocusSearch")
}
