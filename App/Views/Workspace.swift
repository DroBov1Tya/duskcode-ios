// Owner: UI main agent. Port of Workspace.kt: the root screen. Header, drawer with chats
// (compact width) or NavigationSplitView sidebar (regular width), the chat column (at most
// `Dusk.columnWidth` wide) with ZoomChat + Conversation, the running-command strip and the
// Composer; presents `Sheet(page:)`, `Approval`, `CommandCheckpoint` and the error alert.
import DuskCore
import SwiftUI

struct Workspace: View {
    let vm: ChatViewModel
    @State private var page: Page?

    var body: some View {
        ZStack {
            Dusk.sky.ignoresSafeArea()
            if let s = vm.state {
                VStack(spacing: 0) {
                    Brand().padding(12)
                    Divider().overlay(Dusk.line)
                    ZoomChat(saved: s.settings.zoom, save: { vm.execute(.zoom(percent: $0)) }) {
                        Conversation(s: s, vm: vm)
                    }
                    Composer(vm: vm, s: s, show: { page = $0 })
                }
                .frame(maxWidth: Dusk.columnWidth)
            } else {
                ProgressView()
            }
        }
        .sheet(item: $page) { page in
            if let s = vm.state {
                Sheet(page: page, s: s, vm: vm, jump: { _ in }, show: { self.page = $0 })
            }
        }
        .alert(uiString("error"), isPresented: Binding(get: { vm.error != nil }, set: { if !$0 { dismissError() } })) {
            Button(vm.state == nil ? uiString("retry") : uiString("close")) { dismissError() }
        } message: {
            Text(diagnostic(vm.error ?? ""))
        }
    }

    private func dismissError() {
        vm.error = nil
        if vm.state == nil { vm.retry() }
    }
}
