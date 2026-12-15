// Owner: Changes agent. Port of native/src/changes.rs (line diff, unified patches).
// Add further files of this subsystem to this folder.
import Foundation

public struct LineDiffer: Differ {
    public init() {}

    public func compare(before: [String: String], after: [String: String], partial: Bool) -> Changes {
        // TODO(Changes): real diff. Placeholder reports nothing and says so.
        Changes(files: [], partial: partial || before != after)
    }
}
