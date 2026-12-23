public import SQL

extension SQL.Definition where QueryValue: Lease.Attempted {
    public var attempted: SQL.Where<QueryValue.Attempt> {
        QueryValue.Attempt.where { $0[keyPath: QueryValue.Attempt.row].eq(QueryValue.columns.primaryKey) }
    }

    public var number: some SQL.Query.Expression<Cardinal> {
        SQL.Expression("(\(attempted.count() + 1))", as: Cardinal.self)
    }

    public var concluded: some SQL.Query.Expression<Swift.Bool> {
        attempted.where { $0[keyPath: QueryValue.Attempt.next].is(nil) }.exists()
    }

    public var resumption: some SQL.Query.Expression<Lease.Stamp?> {
        attempted.select { $0[keyPath: QueryValue.Attempt.next].max() }
    }
}
