import SwiftUI

@main
struct PortManagerApp: App {
    @StateObject private var whitelistStore = WhitelistStore()
    @StateObject private var viewModel: PortListViewModel

    init() {
        let store = WhitelistStore()
        _whitelistStore = StateObject(wrappedValue: store)
        _viewModel = StateObject(wrappedValue: PortListViewModel(whitelistStore: store))
    }

    var body: some Scene {
        MenuBarExtra("PortManager", systemImage: "network") {
            MenuBarIcon(viewModel: viewModel)
                .environmentObject(whitelistStore)
        }
        .menuBarExtraStyle(.window)
    }
}
