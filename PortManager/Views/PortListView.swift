import SwiftUI

struct PortListView: View {
    @ObservedObject var viewModel: PortListViewModel

    var body: some View {
        VStack(spacing: 0) {
            if let error = viewModel.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
                    .padding(.horizontal, 12)
                    .padding(.top, 8)
            }

            if viewModel.ports.isEmpty {
                VStack(spacing: 8) {
                    Text("No active whitelisted ports")
                        .foregroundColor(.secondary)
                    Text("Add ports to your whitelist to monitor them.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 24)
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(viewModel.ports) { portInfo in
                            PortRowView(portInfo: portInfo) {
                                viewModel.kill(portInfo: portInfo)
                            }
                            Divider()
                        }
                    }
                }
                .frame(maxHeight: 250)
            }
        }
    }
}
