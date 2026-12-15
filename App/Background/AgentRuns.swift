import DuskCore
import Foundation
import Observation

/// Display state of the running turn for the system (Kotlin: background/AgentRuns.kt plus
/// AgentService.kt). Neither the prompt nor tool I/O goes into it.
struct RunProgress: Sendable, Equatable {
    var id: String
    var step: Int64 = 0
    var waiting = false
}

/// Keeps a turn alive when the app leaves the screen and tells the user how it ended.
/// The bookkeeping below is the Android logic. The iOS side still to build on it: hold a
/// background task while `progress != nil` (BGContinuedProcessingTask where available,
/// `beginBackgroundTask` otherwise), and post a local notification (`agent_done`,
/// `agent_failed`, `agent_waiting`) when `result` is set or the run starts waiting while
/// the app is not visible; tapping it opens `duskcode://run`.
@MainActor @Observable
final class AgentRuns {
    private(set) var progress: RunProgress?
    /// The app is on screen. Set from the scene phase.
    @ObservationIgnored var visible = false
    /// Chat of the last run, for opening it from a notification.
    private(set) var lastChat: Int64?
    /// String key of the outcome of a run that ended off screen.
    private(set) var result: String?
    @ObservationIgnored private var cancel: (() -> Void)?
    @ObservationIgnored private var warn: ((String) -> Void)?

    /// A turn is about to start. `stop` stops it; `warning` shows a string key to the user.
    func begin(stop: @escaping () -> Void, warning: @escaping (String) -> Void) {
        guard progress == nil else { return }
        result = nil
        lastChat = nil
        cancel = stop
        warn = warning
        progress = RunProgress(id: UUID().uuidString)
    }

    /// Follow the state after every change.
    func reflect(_ state: Snapshot?, _ gate: CommandGate) {
        guard let run = progress else { return }
        guard let state, let generating = state.generating else {
            if !visible, lastChat != nil {
                result = state != nil && state?.error == nil ? "agent_done" : "agent_failed"
            }
            finish()
            return
        }
        lastChat = generating
        let command = state.command
        progress = RunProgress(id: run.id, step: command?.step ?? run.step, waiting: gate.waiting(command))
    }

    /// The system or the notification asked to stop run `id`.
    func stop(id: String?, timeout: Bool = false) {
        guard let id, progress?.id == id else { return }
        let stop = cancel
        if timeout { warn?("agent_timeout") }
        finish()
        stop?()
    }

    /// Background execution was refused.
    func unavailable() {
        warn?("agent_unavailable")
        finish()
    }

    func finish() {
        cancel = nil
        warn = nil
        progress = nil
    }
}
