// Owner: UI sheets agent. Port of Projects.kt: list, attach, create or edit (name, path,
// environment, instructions) and forget projects. Creating prepares the folder with
// `vm.console.prepare(root:termux:)` before `.saveProject`.
import DuskCore
import SwiftUI

struct Projects: View {
    let s: Snapshot
    let vm: ChatViewModel
    let show: (Page?) -> Void

    var body: some View {
        Placeholder("Projects")
    }
}
