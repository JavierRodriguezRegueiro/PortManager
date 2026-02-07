import SwiftUI

enum Tab: String, CaseIterable {
    case activePorts = "Active Ports"
    case whitelist = "Whitelist"
}

struct MenuBarIcon: View {
    @EnvironmentObject var whitelistStore: WhitelistStore
    @ObservedObject var viewModel: PortListViewModel
    @State private var selectedTab: Tab = .activePorts

    var body: some View {
        VStack(spacing: 0) {
            Text("PortManager")
                .font(.headline)
                .padding(.top, 12)
                .padding(.bottom, 8)

            Picker("", selection: $selectedTab) {
                ForEach(Tab.allCases, id: \.self) { tab in
                    Text(tab.rawValue).tag(tab)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 12)

            Divider()
                .padding(.top, 8)

            switch selectedTab {
            case .activePorts:
                PortListView(viewModel: viewModel)
            case .whitelist:
                WhitelistEditorView()
            }

            Divider()

            HStack {
                Button("Refresh Now") {
                    Task { await viewModel.refresh() }
                }
                Spacer()
                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
            }
            .padding(12)
        }
        .frame(width: 360)
        .onAppear {
            viewModel.startAutoRefresh()
        }
        .onDisappear {
            viewModel.stopAutoRefresh()
        }
        .onReceive(whitelistStore.$whitelist) { _ in
            Task { await viewModel.refresh() }
        }
    }
}
