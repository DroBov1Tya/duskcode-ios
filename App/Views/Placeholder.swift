import SwiftUI

/// Stands in for a view that is not ported yet. Remove once no view uses it.
struct Placeholder: View {
    let name: String

    init(_ name: String) { self.name = name }

    var body: some View {
        Text(name)
            .font(Dusk.mono(13))
            .foregroundStyle(Dusk.muted)
            .frame(maxWidth: .infinity, minHeight: 44)
    }
}
