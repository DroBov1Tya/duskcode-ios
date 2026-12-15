// Owner: Changes/TextStats agent. The Android `text_stats` plugin, inlined
// (native/plugins/text_stats/src/lib.rs): the number of Unicode scalar values.
import Foundation

public enum TextStats {
    public static func count(_ text: String) -> Int64 {
        Int64(text.unicodeScalars.count)
    }
}
