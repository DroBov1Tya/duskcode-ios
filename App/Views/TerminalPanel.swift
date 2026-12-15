// Owner: UI sheets agent. Port of TerminalPanel.kt: the manual terminal, and the two
// dialogs about a command the model asked for.
import DuskCore
import SwiftUI

/// Monospaced, selectable command output.
struct Output: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(Dusk.mono(14))
            .lineSpacing(3)
            .foregroundStyle(Dusk.ink)
            .textSelection(.enabled)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// The terminal sheet: command input (`console.draft`), run / stop, "Check files and
/// output", and the history of the last runs.
struct TerminalPanel: View {
    let s: Snapshot
    let console: Console
    let stopTool: () -> Void
    let settings: () -> Void

    var body: some View {
        Placeholder("TerminalPanel")
    }
}

/// Shown while `vm.commands.needsApproval(cmd)`: approve and run the command, review the
/// output (`vm.console.reviewed`), then send it with `vm.execute(.toolResult(…))`, or stop.
struct Approval: View {
    let cmd: Command
    let vm: ChatViewModel

    var body: some View {
        Placeholder("Approval")
    }
}

/// Shown while `vm.commands.pause` is set: continue with `vm.resume(cmd)` or stop.
struct CommandCheckpoint: View {
    let cmd: Command
    let reason: CommandPause
    let vm: ChatViewModel

    var body: some View {
        Placeholder("CommandCheckpoint")
    }
}
