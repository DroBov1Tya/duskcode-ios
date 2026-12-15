// Owner: Shell agent. The external environment: a-Shell through a user-installed Shortcut.
// shortcuts://x-callback-url/run-shortcut?name=…&input=text&text=…
//   &x-success=duskcode://shell/ok&x-error=duskcode://shell/err
// The Shortcut runs a-Shell "Execute Command" and returns JSON {output,status}; the
// callback arrives through `handle(_:)`. Fallback without the Shortcut: open `ashell:`.
import Foundation

final class AShellShortcut: Shell {
    let environment = ShellEnvironment.aShell

    /// Name of the Shortcut the user installs (Settings explains the setup).
    static let shortcutName = "Duskcode a-Shell"

    func available() async -> Bool { false } // TODO(Shell): canOpenURL("shortcuts:") and "ashell:".

    func run(_ request: ShellRequest) async throws -> ShellOutput {
        throw ShellFailure.notImplemented // TODO(Shell)
    }

    func cancel() async {}

    /// Route a `duskcode://shell/…` callback to the waiting command. Returns false for
    /// other URLs. Called from `ChatViewModel.open(_:)`.
    @MainActor static func handle(_ url: URL) -> Bool {
        guard url.scheme == "duskcode", url.host() == "shell" else { return false }
        return true // TODO(Shell): resume the pending run with the result.
    }
}
