import Foundation

struct Whitelist: Codable, Equatable {
    var ports: Set<UInt16>

    init(ports: Set<UInt16> = []) {
        self.ports = ports
    }

    func contains(_ port: UInt16) -> Bool {
        ports.contains(port)
    }

    mutating func add(_ port: UInt16) {
        ports.insert(port)
    }

    mutating func remove(_ port: UInt16) {
        ports.remove(port)
    }
}
