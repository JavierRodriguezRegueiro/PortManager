import SwiftUI

struct WhitelistEditorView: View {
    @EnvironmentObject var whitelistStore: WhitelistStore
    @State private var portInput: String = ""
    @State private var validationError: String?

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Port:")
                    .foregroundColor(.secondary)
                TextField("e.g. 3000", text: $portInput)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 100)
                    .onSubmit { addPort() }
                Button("Add") { addPort() }
                    .controlSize(.small)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)

            if let error = validationError {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
                    .padding(.horizontal, 12)
            }

            if whitelistStore.sortedPorts.isEmpty {
                Text("No ports in whitelist")
                    .foregroundColor(.secondary)
                    .padding(.vertical, 24)
                    .frame(maxWidth: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(whitelistStore.sortedPorts, id: \.self) { port in
                            HStack {
                                Text("\(port)")
                                    .font(.system(.body, design: .monospaced))
                                Spacer()
                                Button {
                                    whitelistStore.remove(port)
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.secondary)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                            Divider()
                        }
                    }
                }
                .frame(maxHeight: 250)
            }
        }
    }

    private func addPort() {
        let trimmed = portInput.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else {
            validationError = "Enter a port number."
            return
        }
        guard let value = UInt16(trimmed), value > 0 else {
            validationError = "Invalid port. Enter a number between 1 and 65535."
            return
        }
        if whitelistStore.contains(value) {
            validationError = "Port \(value) is already in the whitelist."
            return
        }
        whitelistStore.add(value)
        portInput = ""
        validationError = nil
    }
}
