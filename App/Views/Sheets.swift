// Owner: UI sheets agent. Port of Sheets.kt: the content of every `Page` and the small
// building blocks the panels share.
import DuskCore
import SwiftUI

/// Content of one sheet. `show(nil)` closes, `show(page)` switches; `jump` scrolls the
/// transcript to a message index. Requests go through `vm.execute(_:success:)`, closing on
/// success.
struct Sheet: View {
    let page: Page
    let s: Snapshot
    let vm: ChatViewModel
    let jump: (Int) -> Void
    let show: (Page?) -> Void

    var body: some View {
        Placeholder("Sheet: \(page.rawValue)")
            .padding(24)
            .presentationBackground(Dusk.surface)
    }
}

/// A small muted heading inside a sheet (Kotlin: `Section`).
struct SheetSection: View {
    let title: String

    init(_ title: String) { self.title = title }

    var body: some View {
        Text(title)
            .font(Dusk.text(13, .medium))
            .foregroundStyle(Dusk.muted)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(EdgeInsets(top: 14, leading: 8, bottom: 8, trailing: 0))
    }
}

/// A tappable row with an optional icon, a hint line and a check mark when selected
/// (Kotlin: `Option`).
struct SheetOption: View {
    var icon: String?
    let title: String
    var color: Color = Dusk.ink
    var selected = false
    var hint: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                if let icon { Glyph(icon, size: 21, color: selected ? Dusk.amber : color) }
                VStack(alignment: .leading, spacing: 0) {
                    Text(title).font(Dusk.text(16)).foregroundStyle(selected ? Dusk.amber : color).lineLimit(2)
                    if let hint { Text(hint).font(Dusk.text(13)).foregroundStyle(Dusk.muted) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if selected { Glyph("check", size: 19, color: Dusk.amber) }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(minHeight: 52)
            .background(selected ? Dusk.amber.opacity(0.12) : .clear, in: RoundedRectangle(cornerRadius: 12))
            .contentShape(RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
    }
}

/// Muted explanatory text (Kotlin: `Hint`).
struct Hint: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(Dusk.text(13))
            .lineSpacing(3)
            .foregroundStyle(Dusk.muted)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 6)
            .padding(.vertical, 10)
    }
}

/// A labelled text field (Kotlin: `Field`).
struct SheetField: View {
    enum Kind { case text, url, number, secret }

    let label: String
    @Binding var value: String
    var multiline = false
    var kind = Kind.text

    var body: some View {
        Placeholder("SheetField: \(label)") // TODO(UI sheets)
    }
}

/// A row with a title and a switch (Kotlin: `Toggle`).
struct SheetToggle: View {
    let title: String
    @Binding var enabled: Bool

    var body: some View {
        Toggle(title, isOn: $enabled)
            .font(Dusk.text(15))
            .padding(6)
    }
}

/// The full-width Save button at the bottom of a form (Kotlin: `Save`).
struct SaveButton: View {
    let enabled: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(uiString("save")).frame(maxWidth: .infinity, minHeight: 50)
        }
        .buttonStyle(.borderedProminent)
        .foregroundStyle(Dusk.panel)
        .disabled(!enabled)
        .padding(.top, 16)
    }
}

extension Settings {
    /// Where the context window size came from, in words (Kotlin: `windowDescription`).
    var windowDescription: String {
        "" // TODO(UI sheets)
    }
}
