// Owner: Shell agent. Port of terminal/ProjectFiles.kt: safe entry into a project folder
// and the before/after inventory behind the Changes report.
import DuskCore
import Foundation

func quotePath(_ path: String) -> String {
    "'" + path.replacingOccurrences(of: "'", with: "'\\''") + "'"
}

/// A relative path of plain components: no empty, "." or ".." parts, no control characters.
func validPath(_ path: String) -> Bool {
    !path.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && path.count <= 300
        && !path.unicodeScalars.contains { $0.properties.generalCategory == .control }
        && !path.split(separator: "/", omittingEmptySubsequences: false).contains { $0.isEmpty || $0 == "." || $0 == ".." }
}

/// Shell lines that walk into `path` one component at a time, refusing symlinks, so a
/// missing folder never falls back to HOME. Empty for no project.
func enterProject(_ path: String, create: Bool = false) -> String {
    guard !path.isEmpty else { return "" }
    precondition(validPath(path))
    return path.split(separator: "/").map { component -> String in
        let part = quotePath("./\(component)")
        let make = create ? "([ -d \(part) ] || mkdir \(part)) && " : ""
        return "[ ! -L \(part) ] && \(make)cd \(part) || exit 125"
    }.joined(separator: "\n") + "\n"
}

extension Terminal {
    /// Run `action` between two inventories of the project and attach their difference to
    /// the report. Without a project the action runs alone. See `tracked` and `capture` in
    /// ProjectFiles.kt for the limits (128 files, 32 KiB each, 96 KiB in total) and the
    /// skipped names. On iOS the built-in environment can read the files directly.
    func tracked(root: String, termux: Bool, action: @Sendable () async throws -> Execution) async throws -> Execution {
        try await action() // TODO(Shell): capture before and after, `diff`, set `report.changes`.
    }
}
