// Owner: Context agent. Port of native/src/context.rs and context/windows.rs.
import Foundation

public struct DefaultContextPlanner: ContextPlanner {
    private let tokens: any TokenCounter
    /// The `tools` JSON for a shell (`ChatProvider.tools`), counted into `usage.tools`.
    private let tools: @Sendable (_ termux: Bool) -> String

    public init(tokens: any TokenCounter = O200kTokenCounter(),
                tools: @escaping @Sendable (_ termux: Bool) -> String = { _ in "[]" }) {
        self.tokens = tokens
        self.tools = tools
    }

    public func plan(settings: Settings, remote: Bool, history: [Message], project: Project?,
                     policy: Policy, draft: Int) -> ContextPlan {
        // TODO(Context): port `plan`. Placeholder keeps everything and counts nothing.
        ContextPlan(usage: Usage(reserve: settings.outputLimit, draft: draft),
                    keep: Array(repeating: true, count: history.count), prompt: settings.prompt)
    }

    public func summaryInput(settings: Settings, history: [Message]) throws -> (settings: Settings, history: [Message]) {
        throw DuskError.unavailable // TODO(Context)
    }

    public func knownWindow(model: String) -> Int? { nil } // TODO(Context)

    public func refusedWindow(message: String) -> Int? { nil } // TODO(Context)
}
