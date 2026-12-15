// Owner: UI main agent. Port of Composer.kt: the draft field (`vm.draft`, `vm.edit`), send
// and stop, and the model / effort / examples pickers that open sheets through `show`.
import DuskCore
import SwiftUI

struct Composer: View {
    let vm: ChatViewModel
    let s: Snapshot
    let show: (Page) -> Void

    var body: some View {
        Placeholder("Composer")
    }
}
