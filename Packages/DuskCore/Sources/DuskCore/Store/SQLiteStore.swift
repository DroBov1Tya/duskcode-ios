// Owner: Store agent. Port of native/src/databases/{mod.rs,projects.rs,schema.sql,v3.sql}
// on `import SQLite3`. Add further files of this subsystem to this folder.
import Foundation

/// SQLite-backed `ChatStore`. `path` is a file path or ":memory:".
public final class SQLiteStore: ChatStore, @unchecked Sendable {
    public init(path: String) throws {
        throw DuskError.unavailable // TODO(Store): open, apply schema and migrations.
    }

    public func settings() throws -> Settings { throw DuskError.unavailable }
    public func configure(_ settings: Settings) throws { throw DuskError.unavailable }
    public func active() throws -> Int64 { throw DuskError.unavailable }
    public func list() throws -> [Chat] { throw DuskError.unavailable }
    public func select(_ id: Int64) throws { throw DuskError.unavailable }
    @discardableResult public func newChat() throws -> Int64 { throw DuskError.unavailable }
    public func rename(_ id: Int64, title: String) throws { throw DuskError.unavailable }
    public func delete(_ id: Int64) throws { throw DuskError.unavailable }
    public func history(_ chat: Int64) throws -> [Message] { throw DuskError.unavailable }
    public func append(chat: Int64, role: String, content: String, detail: String, elapsed: Int64?) throws {
        throw DuskError.unavailable
    }
    public func lastMessage(_ chat: Int64) throws -> Int64 { throw DuskError.unavailable }
    public func pin(chat: Int64, message: Int64, pinned: Bool) throws { throw DuskError.unavailable }
    @discardableResult public func fork(chat: Int64, through: Int64, title: String) throws -> Int64 {
        throw DuskError.unavailable
    }
    public func record(message: Int64, activity: ActivityStep) throws { throw DuskError.unavailable }
    public func projects() throws -> [Project] { throw DuskError.unavailable }
    public func projectID(chat: Int64) throws -> Int64? { throw DuskError.unavailable }
    public func attach(chat: Int64, project: Int64?) throws { throw DuskError.unavailable }
    public func saveProject(chat: Int64, project: Project) throws { throw DuskError.unavailable }
    public func forgetProject(_ id: Int64) throws { throw DuskError.unavailable }
    public func policy(chat: Int64) throws -> Policy { throw DuskError.unavailable }
    public func setPolicy(chat: Int64, policy: Policy) throws { throw DuskError.unavailable }
}
