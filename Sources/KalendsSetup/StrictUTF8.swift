/// Text from bytes that must be UTF-8, or nil when they are not.
///
/// The usual decoding replaces each invalid sequence with U+FFFD, so two
/// different byte strings can read back as the same text. Where text decides
/// something — two paths naming one program — that must not happen: bytes
/// that are not UTF-8 give nil, and the caller refuses.
public enum StrictUTF8 {
    public static func decode(_ bytes: some Collection<UInt8>) -> String? {
        // Lossless exactly when the text encodes back to the same bytes.
        // `String(validating:as:)` would say the same, but needs macOS 15.
        // swiftlint:disable:next optional_data_string_conversion
        let text = String(decoding: bytes, as: UTF8.self)
        return text.utf8.elementsEqual(bytes) ? text : nil
    }
}
