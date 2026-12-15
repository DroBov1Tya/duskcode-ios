// Owner: Shell agent. Port of terminal/Terminal.kt: the adapter every command goes
// through, manual or requested by the model.
import DuskCore
import Foundation

final class Terminal: Sendable {
    /// Local comparison of two inventories (`Engine.diff`).
    typealias Diff = @Sendable (_ before: [String: String], _ after: [String: String], _ partial: Bool) -> Changes

    let shells: [ShellEnvironment: any Shell]
    let diff: Diff

    init(shells: [any Shell] = [IOSSystemShell(), AShellShortcut()], diff: @escaping Diff) {
        self.shells = Dictionary(shells.map { ($0.environment, $0) }, uniquingKeysWith: { first, _ in first })
        self.diff = diff
    }

    /// Create the project folder if needed and check that the shell can enter it.
    /// Throws with the text of `project_unavailable`.
    func prepare(root: String, termux: Bool) async throws {
        // TODO(Shell): `enterProject(root, create: true) + "pwd"` with a 10 s timeout.
    }

    /// Run one command in the project (`tracked`, so the report carries file changes).
    /// Never throws for a failing command: the failure is the `output`. Throws only
    /// `CancellationError`.
    func execute(_ command: String, termux: Bool, timeout: Int, root: String = "") async throws -> Execution {
        try await tracked(root: root, termux: termux) {
            let result = try await self.shell(command, termux: termux, timeout: timeout)
            let output = result.code.map { uiString("exit_output", $0, result.text) } ?? result.text
            return Execution(command: command, output: output, termux: termux,
                             report: Report(elapsed: 0, code: result.code, changes: nil), root: root)
        }
    }

    /// The raw call: merged output and exit code, capped at `limit` bytes.
    func shell(_ command: String, termux: Bool, timeout: Int, limit: Int = 32768) async throws -> ShellResult {
        try Task.checkCancellation()
        // TODO(Shell): run through `shells[ShellEnvironment(termux: termux)]`.
        return ShellResult(code: nil, text: uiString("execution_error", "not implemented"))
    }

    /// Stop whatever runs in either environment.
    func cancel() async {
        for shell in shells.values { await shell.cancel() }
    }
}
