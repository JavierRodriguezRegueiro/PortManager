import Foundation

struct PortInfo: Identifiable, Hashable {
    let port: UInt16
    let pid: Int32
    let processName: String

    var id: String { "\(pid)-\(port)" }
}
