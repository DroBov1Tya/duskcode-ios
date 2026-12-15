// Owner: Provider agent. Port of native/src/provider/{mod.rs,response.rs} on URLSession.
// Add further files of this subsystem to this folder.
import Foundation

/// Chat Completions client for any OpenAI-compatible endpoint.
public struct OpenAIProvider: ChatProvider {
    private let tokens: any TokenCounter
    private let planner: any ContextPlanner

    /// `tokens` prices the working window of tool rounds; `planner` reads refused windows.
    public init(tokens: any TokenCounter = O200kTokenCounter(), planner: any ContextPlanner = DefaultContextPlanner()) {
        self.tokens = tokens
        self.planner = planner
    }

    public func complete(_ request: CompletionRequest, handlers: CompletionHandlers) async throws -> String {
        throw DuskError.unavailable // TODO(Provider)
    }

    public func models(endpoint: String, key: String) async throws -> [ModelInfo] {
        throw DuskError.unavailable // TODO(Provider)
    }

    public func tools(termux: Bool) -> String {
        "[]" // TODO(Provider)
    }
}
