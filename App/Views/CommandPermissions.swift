// Owner: UI sheets agent. Port of CommandPermissions.kt: choose Ask / Auto-run / Bypass
// with the risk confirmation (`gate.choose`, `gate.revoke`).
import DuskCore
import SwiftUI

struct CommandPermissions: View {
    let s: Snapshot
    let gate: CommandGate
    let show: (Page?) -> Void

    var body: some View {
        Placeholder("CommandPermissions")
    }
}
