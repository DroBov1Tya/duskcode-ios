// Owner: UI sheets agent. Port of SettingsPanel.kt: provider (endpoint, key, model,
// catalog), appearance (language, text size, code wrap), system prompt, limits, terminal
// and tools (environment, a-Shell setup, steps), background activity.
import DuskCore
import SwiftUI

/// The provider's model list with a load button; `select` gets the chosen id.
struct Models: View {
    let endpoint: String
    let key: String?
    let vm: ChatViewModel
    let select: (String) -> Void

    var body: some View {
        Placeholder("Models")
    }
}

/// `connect` opens straight on the provider form (Page.provider).
struct SettingsPanel: View {
    let s: Snapshot
    let vm: ChatViewModel
    let connect: Bool
    let close: () -> Void

    var body: some View {
        Placeholder("SettingsPanel")
    }
}
