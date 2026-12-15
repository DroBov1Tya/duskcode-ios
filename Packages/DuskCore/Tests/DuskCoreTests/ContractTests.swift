import Foundation
import Testing
@testable import DuskCore

private func json(_ value: some Encodable) throws -> [String: Any] {
    let data = try JSONEncoder().encode(value)
    return try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
}

private func roundTrip<T: Codable & Equatable>(_ value: T) throws {
    let data = try JSONEncoder().encode(value)
    #expect(try JSONDecoder().decode(T.self, from: data) == value)
}

private let step = ActivityStep(command: "ls", termux: false, path: "demo", output: "exit 0\n", stopped: false,
    report: Report(elapsed: 12, code: 0, changes: Changes(files: [
        FileDiff(path: "a.txt", kind: "modified", added: 1, removed: 1, patch: "-b\n+c\n", truncated: false),
    ], partial: false)))

private let snapshot = Snapshot(
    active: 2,
    projects: [Project(id: 1, name: "Demo", path: "demo", termux: true, note: "n")],
    policy: Policy(turns: 3, threshold: 80, note: "keep"),
    chats: [Chat(id: 2, title: "Second", project: 1), Chat(id: 1, title: "")],
    messages: [
        Message(role: "user", content: "hi", id: 5, pinned: true, actions: [step]),
        Message(role: "assistant", content: "hello", detail: "dusk.meter:1:2:m", elapsed: 900, id: 6),
    ],
    settings: Settings(endpoint: "https://example.org/v1", remoteModel: "gpt-4o", autoLimit: 128_000, limitSource: "family"),
    usage: Usage(system: 10, tools: 20, history: 30, project: 4, note: 5, reserve: 6, omitted: 1, pinned: 7, draft: 8, live: 9),
    remote: true, hasKey: true, generating: 2, partial: "he", elapsed: 150,
    command: Command(id: 12, text: "ls", server: "https://example.org/v1", termux: true, timeout: 30, root: "demo",
                     message: 5, step: 2, position: 1, batch: 2)
)

@Test func requestUsesTheAndroidWireShape() throws {
    let send = try json(Request.send(text: "hi"))
    #expect(send["op"] as? String == "send")
    #expect(send["text"] as? String == "hi")
    #expect(send.count == 2)

    let result = try json(Request.toolResult(ToolResult(id: 7, output: "ok", report: Report(elapsed: 5, code: 0), incremental: true)))
    #expect(result["op"] as? String == "toolResult")
    #expect(result["id"] as? Int == 7)
    #expect(result["incremental"] as? Bool == true)
    #expect((result["report"] as? [String: Any])?["elapsed"] as? Int == 5)

    #expect(try json(Request.new).keys.sorted() == ["op"])
    let configure = try json(Request.configure(settings: .default, remote: false, key: nil))
    #expect(configure["key"] == nil)
    #expect((configure["settings"] as? [String: Any])?["remoteModel"] as? String == "")
}

@Test func everyRequestRoundTrips() throws {
    let all: [Request] = [
        .saveProject(chat: 1, project: Project(id: 0, name: "P", path: "p/q", termux: false, note: "")),
        .attach(chat: 1, project: 3), .attach(chat: 1, project: nil), .forgetProject(id: 3),
        .context(chat: 1, policy: Policy(turns: -1, threshold: 0, note: "x")),
        .summarize(chat: 1, endpoint: "https://e/v1", model: "m"), .estimate(chat: 1, text: "t"),
        .diff(before: ["a": "1"], after: ["a": "2", "b": ""], partial: true),
        .open(path: "/tmp/dusk.db", plugins: ""), .poll, .refresh, .markdown(text: "# t"),
        .pin(chat: 1, id: 2, pinned: true), .fork(chat: 1, id: 2, title: "copy"), .count(text: "t"),
        .new, .select(id: 4), .rename(text: "name"), .delete,
        .configure(settings: Settings(effort: "high", zoom: 120), remote: true, key: "k"),
        .send(text: "hello"), .catalogLimit(endpoint: "https://e/v1", model: "m", limit: 8192),
        .zoom(percent: 90), .models(endpoint: "https://e/v1", key: nil),
        .toolResult(ToolResult(id: 9, output: "out", report: step.report)), .stop,
    ]
    #expect(Set(all.map(\.op)).count == 25)
    for request in all { try roundTrip(request) }
}

@Test func requestDecodesAndroidJSON() throws {
    let text = #"{"op":"toolResult","id":3,"output":"done"}"#
    let request = try JSONDecoder().decode(Request.self, from: Data(text.utf8))
    #expect(request == .toolResult(ToolResult(id: 3, output: "done", report: nil, incremental: false)))
    let attach = try JSONDecoder().decode(Request.self, from: Data(#"{"op":"attach","chat":1,"project":null}"#.utf8))
    #expect(attach == .attach(chat: 1, project: nil))
    #expect(throws: DecodingError.self) {
        try JSONDecoder().decode(Request.self, from: Data(#"{"op":"nope"}"#.utf8))
    }
}

@Test func snapshotRoundTripsWithAndroidKeys() throws {
    try roundTrip(snapshot)
    let object = try json(snapshot)
    #expect(Set(object.keys) == ["active", "projects", "policy", "chats", "messages", "settings", "usage",
                                 "remote", "hasKey", "generating", "partial", "elapsed", "command"])
    #expect(Set(try json(snapshot.settings).keys) == [
        "effort", "prompt", "sendEffort", "rememberProvider", "endpoint", "remoteModel", "autoLimit", "limitSource",
        "zoom", "stream", "outputLimit", "timeout", "termux", "terminalTool", "commandTimeout", "steps", "wrapCode",
    ])
    #expect(Set(try json(snapshot.usage).keys) == ["system", "tools", "history", "mcp", "project", "note", "reserve",
                                                   "omitted", "pinned", "draft", "live"])
}

@Test func snapshotDecodesRustOutput() throws {
    let text = """
    {"active":1,"projects":[],"policy":{"turns":0,"threshold":85,"note":""},"chats":[{"id":1,"title":"","project":null}],
     "messages":[{"id":1,"pinned":false,"actions":[],"role":"user","content":"q","detail":"","elapsed":null}],
     "settings":{"effort":"medium"},"usage":{"system":1,"tools":0,"history":0,"mcp":0,"project":0,"note":0,"reserve":0,
     "omitted":0,"pinned":0,"draft":0,"live":0},"remote":false,"hasKey":false,"generating":null,"partial":"",
     "elapsed":0,"command":null,"error":null}
    """
    let decoded = try JSONDecoder().decode(Snapshot.self, from: Data(text.utf8))
    #expect(decoded.settings == .default)
    #expect(decoded.generating == nil && decoded.command == nil && decoded.error == nil)
    #expect(decoded.messages[0].elapsed == nil)
}

@Test func settingsDefaultsAndValidation() throws {
    let s = Settings.default
    #expect(s.effort == "medium" && s.zoom == 100 && s.stream && s.timeout == 90 && s.commandTimeout == 30)
    #expect(!s.sendEffort && !s.rememberProvider && !s.termux && !s.terminalTool && !s.wrapCode)
    #expect(s.autoLimit == 0 && s.outputLimit == 0 && s.steps == 0 && s.limitSource.isEmpty)
    #expect(s.prompt.hasPrefix("Ты Duskcode"))
    try s.validate(remote: false)
    #expect(throws: DuskError.httpsRequired) { try s.validate(remote: true) }

    var remote = Settings(endpoint: "https://example.org/v1", remoteModel: "llm")
    try remote.validate(remote: true)
    for bad in ["http://example.org", "https://user:key@example.org", "https://example.org/?key=secret", "https://example.org/#x"] {
        remote.endpoint = bad
        #expect(throws: DuskError.invalidURL) { try remote.validate(remote: true) }
    }
    remote.endpoint = "example.org"
    #expect(throws: DuskError.httpsRequired) { try remote.validate(remote: true) }
    remote.endpoint = "https://example.org/v1"
    remote.remoteModel = "  "
    #expect(throws: DuskError.modelRequired) { try remote.validate(remote: true) }
    try remote.validate(remote: false)

    #expect(throws: DuskError.invalidEffort) { try Settings(effort: "extreme").validate(remote: false) }
    #expect(throws: DuskError.invalidZoom) { try Settings(zoom: 64).validate(remote: false) }
    #expect(throws: DuskError.invalidTimeout) { try Settings(timeout: 4).validate(remote: false) }
    #expect(throws: DuskError.invalidTimeout) { try Settings(commandTimeout: 301).validate(remote: false) }
    #expect(throws: DuskError.invalidLimits) { try Settings(autoLimit: 100, outputLimit: 101).validate(remote: false) }
    #expect(throws: DuskError.invalidLimits) { try Settings(steps: 1_000_000).validate(remote: false) }
}

@Test func snapshotHelpersFollowTheProject() {
    #expect(snapshot.project?.name == "Demo")
    #expect(snapshot.shell && snapshot.root == "demo")
    #expect(snapshot.project(for: 1) == nil)
    #expect(snapshot.usage.total == 10 + 20 + 30 + 4 + 5 + 9 + 8)
    #expect(DuskError.window(8192).name == "dusk.window")
}

@Test func progressAndReceiptMergeLikeTheKotlinBridge() {
    let next = Command(id: 13, text: "pwd", server: "s", termux: true, timeout: 30)
    let progressed = snapshot.applying(TurnProgress(chat: 2, live: 42, partial: "hello", elapsed: 300, command: next))
    #expect(progressed.partial == "hello" && progressed.usage.live == 42 && progressed.elapsed == 300)
    #expect(progressed.command == next && progressed.messages == snapshot.messages)

    var elsewhere = snapshot
    elsewhere.active = 1
    let hidden = elsewhere.applying(TurnProgress(chat: 2, live: 42, partial: "hello", elapsed: 300))
    #expect(hidden.partial.isEmpty && hidden.usage.live == snapshot.usage.live && hidden.command == nil)

    let receipt = Receipt(chat: 2, message: 5, live: 77, action: step)
    let merged = snapshot.applying(receipt)
    #expect(merged.command == nil && merged.usage.live == 77 && merged.messages[0].actions.count == 2)
    let foreign = elsewhere.applying(receipt)
    #expect(foreign.command == nil && foreign.messages == snapshot.messages && foreign.usage.live == 9)
}

@Test func engineRoutesPureHelpersToItsDependencies() async {
    struct Doubler: TokenCounter { func count(_ text: String) -> Int { text.count * 2 } }
    var dependencies = Engine.Dependencies.live
    dependencies.tokens = Doubler()
    dependencies.openStore = { _ in throw DuskError.crash }
    let engine = Engine(dependencies: dependencies)
    #expect(engine.count("abc") == 6)
    #expect(TextStats.count("Я🧑") == 2)
    await #expect(throws: DuskError.notOpen) { try await engine.execute(.refresh) }
    await #expect(throws: DuskError.crash) { try await engine.execute(.open(path: ":memory:", plugins: "")) }
}
