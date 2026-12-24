public import ISO_9075_3

extension Lease {
    public enum Refusal: Swift.Error, Hashable, Sendable {
        case notFound
        case misnumbered(Cardinal)
        case unavailable
    }
}

extension Lease.Refusal: SQL.Failure {
    public init(_ error: ISO.`9075`.`3`.Error) {
        self = .unavailable
    }
}
