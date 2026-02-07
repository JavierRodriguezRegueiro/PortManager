import Foundation
import Darwin

enum KillError: LocalizedError {
    case noSuchProcess
    case permissionDenied
    case unknown(Int32)

    var errorDescription: String? {
        switch self {
        case .noSuchProcess:
            return "Process no longer exists."
        case .permissionDenied:
            return "Permission denied. Try running as root."
        case .unknown(let code):
            return "Kill failed with error code \(code)."
        }
    }
}

struct ProcessKiller {
    func kill(pid: Int32) throws {
        let result = Darwin.kill(pid, SIGKILL)
        guard result != 0 else { return }

        switch errno {
        case ESRCH:
            throw KillError.noSuchProcess
        case EPERM:
            throw KillError.permissionDenied
        default:
            throw KillError.unknown(errno)
        }
    }
}
