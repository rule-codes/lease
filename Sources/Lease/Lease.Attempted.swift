extension Lease {
    public protocol Attempted: Lease.Table {
        associatedtype Attempt: Lease.Attempt where Attempt.Row == Self

        static var limit: KeyPath<Definition, SQL.Columns.Stored<Self, Cardinal>> { get }

        static var scheduled: KeyPath<Definition, SQL.Columns.Stored<Self, Lease.Stamp>> { get }
    }
}
