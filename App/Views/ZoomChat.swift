// Owner: UI main agent. Port of ZoomChat.kt: pinch to scale the transcript text between
// 65 and 200 percent, with a short percent label; `save` is called when the pinch ends.
import SwiftUI

struct ZoomChat<Content: View>: View {
    let saved: Int
    let save: (Int) -> Void
    @ViewBuilder let content: () -> Content

    var body: some View {
        content() // TODO(UI main)
    }
}

private struct ZoomKey: EnvironmentKey {
    static let defaultValue: CGFloat = 1
}

private struct PinchingKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// Transcript zoom as a factor (1 = 100 %). Text in the transcript multiplies its size by it.
    var zoom: CGFloat {
        get { self[ZoomKey.self] }
        set { self[ZoomKey.self] = newValue }
    }

    /// True during a pinch, so expensive rows can skip work (Kotlin: `LocalPinching`).
    var pinching: Bool {
        get { self[PinchingKey.self] }
        set { self[PinchingKey.self] = newValue }
    }
}
