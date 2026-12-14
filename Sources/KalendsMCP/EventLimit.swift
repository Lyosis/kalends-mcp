/// How many events `list_events` and `search_events` return at most.
///
/// Before this, the value was rounded (2.5 gave 3), raised to 1 when it was 0
/// or negative, and replaced by the default when it was not a number — each
/// time with a success. Above the maximum it is still capped: the result says
/// `truncated` and gives the `total`, so nothing is hidden.
enum EventLimit {

    static let `default` = 100
    static let maximum = 500

    static func read(_ arguments: JSONValue) throws -> Int {
        guard let limit = try WholeNumber.read(arguments, "limit", unit: "events") else {
            return `default`
        }
        guard limit >= 1 else {
            throw ToolFailure("limit must be at least 1, not \(limit).")
        }
        return min(limit, maximum)
    }
}
