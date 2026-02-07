import Foundation
import SwiftUI

@MainActor
final class PortListViewModel: ObservableObject {
    @Published var ports: [PortInfo] = []
    @Published var errorMessage: String?

    private let scanner = PortScanner()
    private let killer = ProcessKiller()
    private var refreshTask: Task<Void, Never>?

    private let whitelistStore: WhitelistStore

    init(whitelistStore: WhitelistStore) {
        self.whitelistStore = whitelistStore
    }

    func startAutoRefresh() {
        stopAutoRefresh()
        refreshTask = Task {
            while !Task.isCancelled {
                await refresh()
                try? await Task.sleep(nanoseconds: 5_000_000_000)
            }
        }
    }

    func stopAutoRefresh() {
        refreshTask?.cancel()
        refreshTask = nil
    }

    func refresh() async {
        let allPorts = await scanner.scan()
        let whitelisted = whitelistStore.whitelist.ports
        ports = allPorts.filter { whitelisted.contains($0.port) }
    }

    func kill(portInfo: PortInfo) {
        do {
            try killer.kill(pid: portInfo.pid)
            errorMessage = nil
            ports.removeAll { $0.id == portInfo.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
