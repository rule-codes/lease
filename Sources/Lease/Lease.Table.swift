extension Lease {
    public protocol Table: SQL.Keyed.Table where PrimaryKey: SQL.Query.Bindable {
        static var expiry: KeyPath<Definition, SQL.Columns.Stored<Self, Lease.Stamp>> { get }
    }
}
