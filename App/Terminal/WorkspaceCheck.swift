// Owner: Shell agent. Port of terminal/WorkspaceCheck.kt.
import Foundation

extension Terminal {
    /// "Check files and output": four commands through the same adapter that create, edit,
    /// rename and delete a file in a random folder and check stdout, stderr and exit code 7.
    func checkWorkspace(termux: Bool, timeout: Int, root: String = "") async throws -> Execution {
        try Task.checkCancellation()
        // TODO(Shell)
        return Execution(command: uiString("test_files", ".dusk-check"),
                         output: uiString("check_failed", uiString("create_step"), "not implemented"), termux: termux)
    }
}
