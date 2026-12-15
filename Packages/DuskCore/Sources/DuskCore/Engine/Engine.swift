// Owner: Engine agent. Port of native/src/app.rs (`App`, `Turn`, `dispatch`) and of the
// routing in native/src/bridge.rs `handle`. Add further files of this subsystem to this
// folder. The public API below is the contract with the app; keep it stable.
import Foundation

/// The core of the app: one chat database, one provider connection and at most one running
/// turn. The UI talks only to this type (Kotlin: `ChatBridge`/`Bridge`).
///
/// State machine (see `App::run`, `App::send`, `App::collect`, `App::submit`):
/// - `execute(.open)` must come first; anything else throws `dusk.not_open`.
/// - `execute(.send)` stores the user message and starts a turn: a task running
///   `ChatProvider.complete`. While it runs `Snapshot.generating` is its chat. Requests that
///   need an idle engine throw `dusk.busy`.
/// - The turn reports through `CompletionHandlers`. Each event updates the turn (`partial`,
///   `live`, usage meter, window) and is broadcast as `EngineUpdate.progress`. A tool call
///   suspends the provider in `ask` and shows up as `command` (with `root` and `message`
///   filled) until a matching `submit`/`.toolResult` arrives; a wrong id throws `dusk.stale`.
/// - When the task returns, the answer is stored with `detail` and elapsed time, or the
///   error is kept, and `EngineUpdate.snapshot` is broadcast.
/// - `execute(.stop)` cancels the task, records a pending command as stopped and stores the
///   partial answer with detail "dusk.stopped".
/// The API key lives only in memory here and never appears in a snapshot.
public actor Engine {
    /// The subsystems the engine is built from. Tests pass fakes.
    public struct Dependencies: Sendable {
        /// Open (and create or migrate) the database at a path.
        public var openStore: @Sendable (_ path: String) throws -> any ChatStore
        public var provider: any ChatProvider
        public var tokens: any TokenCounter
        public var planner: any ContextPlanner
        public var markdown: any MarkdownParser
        public var differ: any Differ
        /// Character count for the `dusk.stats` detail of a sent message; nil leaves the
        /// detail as the bare model name (Android: plugin failed to load).
        public var textStats: @Sendable (_ text: String) -> Int64?

        public init(openStore: @escaping @Sendable (_ path: String) throws -> any ChatStore,
                    provider: any ChatProvider, tokens: any TokenCounter, planner: any ContextPlanner,
                    markdown: any MarkdownParser, differ: any Differ,
                    textStats: @escaping @Sendable (_ text: String) -> Int64?) {
            self.openStore = openStore
            self.provider = provider
            self.tokens = tokens
            self.planner = planner
            self.markdown = markdown
            self.differ = differ
            self.textStats = textStats
        }

        /// The real subsystems.
        public static var live: Dependencies {
            let tokens = O200kTokenCounter()
            let provider = OpenAIProvider(tokens: tokens, planner: DefaultContextPlanner(tokens: tokens))
            return Dependencies(
                openStore: { try SQLiteStore(path: $0) },
                provider: provider,
                tokens: tokens,
                planner: DefaultContextPlanner(tokens: tokens, tools: { provider.tools(termux: $0) }),
                markdown: DuskMarkdownParser(),
                differ: LineDiffer(),
                textStats: { TextStats.count($0) }
            )
        }
    }

    private let dependencies: Dependencies
    private var store: (any ChatStore)?
    private var subscribers: [UUID: AsyncStream<EngineUpdate>.Continuation] = [:]

    public init(dependencies: Dependencies = .live) {
        self.dependencies = dependencies
    }

    // MARK: State

    /// Apply a request and return the new state. Port of `App::run` behind `dispatch`.
    /// `.open` opens the store on first use. `.poll` behaves as `.refresh`. The direct cases
    /// (`.summarize`, `.diff`, `.estimate`, `.markdown`, `.count`, `.models`) are not state
    /// changes: use the typed methods; here they throw `dusk.unavailable`.
    /// A turn error that surfaced since the last snapshot is returned in `Snapshot.error`.
    public func execute(_ request: Request) async throws -> Snapshot {
        if case let .open(path, _) = request, store == nil {
            store = try dependencies.openStore(path)
        }
        guard store != nil else { throw DuskError.notOpen }
        throw DuskError.unavailable // TODO(Engine): port `App::run`.
    }

    /// Answer the pending command and resume the turn. Port of `App::submit` (the
    /// incremental path): records the step with the turn's user message, adds the command
    /// and output to `live`, and returns only the new step. Merge it with
    /// `Snapshot.applying(_:)`. Throws `dusk.finished` without a turn, `dusk.stale` when
    /// `result.id` is not the pending command, `dusk.cancelled` when the turn is gone.
    public func submit(_ result: ToolResult) async throws -> Receipt {
        throw DuskError.unavailable // TODO(Engine)
    }

    /// Progress of the running turn and its end, for as long as the caller iterates. Each
    /// call returns an independent stream; a subscriber that joins during a turn first gets
    /// the current progress. Streams finish when the engine is deallocated.
    public nonisolated func updates() -> AsyncStream<EngineUpdate> {
        let (stream, continuation) = AsyncStream.makeStream(of: EngineUpdate.self)
        let id = UUID()
        continuation.onTermination = { [weak self] _ in
            Task { await self?.unsubscribe(id) }
        }
        Task { await subscribe(id, continuation) }
        return stream
    }

    private func subscribe(_ id: UUID, _ continuation: AsyncStream<EngineUpdate>.Continuation) {
        subscribers[id] = continuation
        // TODO(Engine): yield the current `TurnProgress` when a turn is running.
    }

    private func unsubscribe(_ id: UUID) {
        subscribers[id] = nil
    }

    /// Send an update to every subscriber.
    private func broadcast(_ update: EngineUpdate) {
        for continuation in subscribers.values { continuation.yield(update) }
    }

    // MARK: Queries

    /// Usage of the next request of `chat` if `text` were sent now. Port of the `Estimate`
    /// branch of `dispatch`: `ContextPlanner.plan` with the trimmed draft's token count.
    public func estimate(chat: Int64, text: String) async throws -> Usage {
        guard store != nil else { throw DuskError.notOpen }
        throw DuskError.unavailable // TODO(Engine)
    }

    /// Ask the provider for handoff notes of the active chat. Port of the `Summarize` branch
    /// of `dispatch`: throws `dusk.stale` unless connected, idle, `chat` is active and
    /// endpoint and model still match the settings; the engine stays usable while it runs.
    public func summarize(chat: Int64, endpoint: String, model: String) async throws -> String {
        guard store != nil else { throw DuskError.notOpen }
        throw DuskError.unavailable // TODO(Engine)
    }

    /// The provider's model catalog. With `key` nil the key in memory is used when
    /// `endpoint` is the configured one, else no key. Port of the `Models` branch.
    public func models(endpoint: String, key: String?) async throws -> [ModelInfo] {
        guard store != nil else { throw DuskError.notOpen }
        throw DuskError.unavailable // TODO(Engine)
    }

    // MARK: Pure helpers (no engine state, callable from any thread)

    public nonisolated func markdown(_ text: String) -> [MarkdownBlock] {
        dependencies.markdown.parse(text)
    }

    public nonisolated func diff(before: [String: String], after: [String: String], partial: Bool) -> Changes {
        dependencies.differ.compare(before: before, after: after, partial: partial)
    }

    /// Tokens in `text`.
    public nonisolated func count(_ text: String) -> Int {
        dependencies.tokens.count(text)
    }
}
