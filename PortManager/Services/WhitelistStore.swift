import Foundation

final class WhitelistStore: ObservableObject {
    private static let key = "PortManager.whitelist"

    @Published var whitelist: Whitelist {
        didSet { save() }
    }

    init() {
        if let data = UserDefaults.standard.data(forKey: Self.key),
           let decoded = try? JSONDecoder().decode(Whitelist.self, from: data) {
            self.whitelist = decoded
        } else {
            self.whitelist = Whitelist()
        }
    }

    func add(_ port: UInt16) {
        whitelist.add(port)
    }

    func remove(_ port: UInt16) {
        whitelist.remove(port)
    }

    func contains(_ port: UInt16) -> Bool {
        whitelist.contains(port)
    }

    var sortedPorts: [UInt16] {
        whitelist.ports.sorted()
    }

    private func save() {
        if let data = try? JSONEncoder().encode(whitelist) {
            UserDefaults.standard.set(data, forKey: Self.key)
        }
    }
}
