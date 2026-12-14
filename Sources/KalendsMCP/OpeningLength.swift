/// How long an opening `find_free_slots` looks for must be, in minutes.
///
/// Before this, the value was rounded: 30.5 looked for 31 minutes, with a
/// success.
enum OpeningLength {

    static func read(_ arguments: JSONValue) throws -> Int {
        guard let minutes = try WholeNumber.read(arguments, "durationMinutes", unit: "minutes") else {
            throw ToolFailure("durationMinutes is required: how long the opening must be, in minutes.")
        }
        guard minutes >= 1 else {
            throw ToolFailure("durationMinutes must be at least 1, not \(minutes).")
        }
        return minutes
    }
}
