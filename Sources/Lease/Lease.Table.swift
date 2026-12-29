extension Lease {
    public protocol Table: SQL.Keyed.Table where PrimaryKey: SQL.Query.Bindable {
        static var expiry: KeyPath<Definition, SQL.Columns.Stored<Self, Lease.Stamp>> { get }
    }
}

extension Lease.Table {
    public static var withdrawn: SQL.Where<Self> {
        Self.where { $0[keyPath: expiry].eq(Lease.Stamp(Lease.withdrawn)) }
    }
}
