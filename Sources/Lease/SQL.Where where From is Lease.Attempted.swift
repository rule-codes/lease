public import ISO_9075_3
public import SQL

extension SQL.Where where From: Lease.Attempted {
    public func due(at moment: Time.Instant) -> Self {
        self.where { !$0.concluded && ($0.resumption ?? $0[keyPath: From.scheduled]) <= Lease.Stamp(moment) }
    }

    public func leased(
        at moment: Time.Instant,
        until end: Time.Instant,
        limit: Cardinal,
        on connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.`3`.Error) -> [(row: From.QueryOutput, number: Cardinal)] where From.PrimaryKey.QueryOutput: Swift.Comparable {
        let taken = try due(at: moment)
            .order { ($0[keyPath: From.scheduled], $0.primaryKey) }
            .take(at: moment, until: end, limit: limit)
            .returning { ($0, $0.number, $0[keyPath: From.scheduled], $0.primaryKey) }
            .fetch.all(connection)
        return
            taken
            .sorted { ($0.2, $0.3) < ($1.2, $1.3) }
            .map { (row: $0.0, number: $0.1) }
    }
}
