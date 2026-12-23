extension Lease {
    public protocol Attempt: SQL.Table, Sendable {
        associatedtype Row: Lease.Attempted

        static var row: KeyPath<Definition, SQL.Columns.Stored<Self, Row.PrimaryKey>> { get }

        static var number: KeyPath<Definition, SQL.Columns.Stored<Self, Cardinal>> { get }

        static var next: KeyPath<Definition, SQL.Columns.Stored<Self, Lease.Stamp?>> { get }
    }
}
