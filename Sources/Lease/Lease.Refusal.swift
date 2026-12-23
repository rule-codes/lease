public import ISO_9075_Call_Level_Interface

extension Lease {
    public enum Refusal: Swift.Error, Hashable, Sendable {
        case notFound
        case misnumbered(Cardinal)
        case unavailable
    }
}

extension Lease.Refusal: SQL.Failure {
    public init(_ error: ISO.`9075`.Error) {
        self = .unavailable
    }
}
