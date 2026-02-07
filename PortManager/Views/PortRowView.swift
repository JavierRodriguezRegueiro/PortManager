import SwiftUI

struct PortRowView: View {
    let portInfo: PortInfo
    let onKill: () -> Void

    @State private var showConfirmation = false

    var body: some View {
        HStack {
            Text(":\(portInfo.port)")
                .font(.system(.body, design: .monospaced))
                .fontWeight(.medium)

            Text(portInfo.processName)
                .foregroundColor(.secondary)

            Text("(PID \(portInfo.pid))")
                .foregroundColor(.secondary)
                .font(.caption)

            Spacer()

            Button("Kill") {
                showConfirmation = true
            }
            .buttonStyle(.borderedProminent)
            .tint(.red)
            .controlSize(.small)
            .confirmationDialog(
                "Kill \(portInfo.processName) on port \(portInfo.port)?",
                isPresented: $showConfirmation,
                titleVisibility: .visible
            ) {
                Button("Kill Process", role: .destructive) {
                    onKill()
                }
            } message: {
                Text("This will send SIGKILL to PID \(portInfo.pid). The process will be terminated immediately.")
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
    }
}
