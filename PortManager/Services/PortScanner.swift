import Foundation

struct PortScanner {
    func scan() async -> [PortInfo] {
        guard let lsofOutput = runProcess("/usr/sbin/lsof", arguments: ["-iTCP", "-sTCP:LISTEN", "-nP"]) else {
            return []
        }

        let lines = lsofOutput.components(separatedBy: "\n")
        var seen = Set<String>()
        var results: [PortInfo] = []

        for line in lines.dropFirst() {
            let columns = line.split(separator: " ", omittingEmptySubsequences: true)
            guard columns.count >= 9 else { continue }
            guard columns[4] == "IPv4" || columns[4] == "IPv6" else { continue }

            guard let pid = Int32(columns[1]) else { continue }

            let nameField = String(columns[8])
            guard let colonIndex = nameField.lastIndex(of: ":") else { continue }
            let portString = nameField[nameField.index(after: colonIndex)...]
            guard let port = UInt16(portString) else { continue }

            let key = "\(pid)-\(port)"
            guard !seen.contains(key) else { continue }
            seen.insert(key)

            let processName = resolveProcessName(pid: pid)
            results.append(PortInfo(port: port, pid: pid, processName: processName))
        }

        return results.sorted { $0.port < $1.port }
    }

    private func resolveProcessName(pid: Int32) -> String {
        guard let output = runProcess("/bin/ps", arguments: ["-p", "\(pid)", "-o", "comm="]) else {
            return "unknown"
        }
        let name = output.trimmingCharacters(in: .whitespacesAndNewlines)
        if name.isEmpty { return "unknown" }
        return (name as NSString).lastPathComponent
    }

    private func runProcess(_ path: String, arguments: [String]) -> String? {
        let process = Process()
        let pipe = Pipe()

        process.executableURL = URL(fileURLWithPath: path)
        process.arguments = arguments
        process.standardOutput = pipe
        process.standardError = FileHandle.nullDevice

        do {
            try process.run()
            process.waitUntilExit()
        } catch {
            return nil
        }

        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        return String(data: data, encoding: .utf8)
    }
}
