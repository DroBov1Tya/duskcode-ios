// Owner: Shell agent. The built-in environment: ios_system in-process (`import IOSSystem`).
// One serial queue, cwd set before every command, stdin /dev/null, stdout/stderr through
// pipes read off-thread, exit code from ios_system()/ios_getCommandStatus(), timeout and
// stop through ios_kill(), `sideLoading = false`. See "Shell" in the port spec.
import Foundation

final class IOSSystemShell: Shell {
    let environment = ShellEnvironment.ios

    /// Documents/workspace: HOME of the built-in shell and the root of its projects.
    static var workspace: URL {
        URL.documentsDirectory.appending(path: "workspace", directoryHint: .isDirectory)
    }

    func available() async -> Bool { true }

    func run(_ request: ShellRequest) async throws -> ShellOutput {
        throw ShellFailure.notImplemented // TODO(Shell)
    }

    func cancel() async {}
}

enum ShellFailure: Error {
    case notImplemented
}
