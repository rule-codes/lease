public import Lease
public import SQL
public import SQL_Test_Support

extension Lease.Laws {
    public static func holding<Held: Lease.Table>(
        _ row: Held,
        on connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.`3`.Error) -> [SQL_Test_Support::Laws.Violation] {
        let laws = SQL_Test_Support::Laws.Collector()
        let end = SQL_Test_Support::Laws.instant(1_060)
        let kept = Held.find(Held.PrimaryKey(output: row.primaryKey))
        try Held.insert { row }.execute(connection)
        laws.expect("a row that is not held is free", try kept.free(at: SQL_Test_Support::Laws.instant(1_000)).fetch.exists(connection), true)
        try kept.hold(until: end).execute(connection)
        laws.expect("a held row is not free before its hold ends", try kept.free(at: SQL_Test_Support::Laws.instant(1_059)).fetch.exists(connection), false)
        laws.expect("a held row is free when its hold ends", try kept.free(at: end).fetch.exists(connection), true)
        laws.expect("a held row is not withdrawn", try Held.withdrawn.find(Held.PrimaryKey(output: row.primaryKey)).fetch.exists(connection), false)
        try kept.withdraw().execute(connection)
        laws.expect("a withdrawn row is not free", try kept.free(at: end).fetch.exists(connection), false)
        laws.expect("a withdrawn row is withdrawn", try Held.withdrawn.find(Held.PrimaryKey(output: row.primaryKey)).fetch.exists(connection), true)
        return laws.violations
    }

    public static func attempting<Tried: Lease.Attempted>(
        _ row: Tried,
        on connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        attempt: (_ number: Cardinal, _ next: Time.Instant?) -> Tried.Attempt
    ) throws(Lease.Refusal) -> [SQL_Test_Support::Laws.Violation] {
        let laws = SQL_Test_Support::Laws.Collector()
        let kept = Tried.find(Tried.PrimaryKey(output: row.primaryKey))
        let (limit, due) = try Lease.Refusal.database { () throws(ISO.`9075`.`3`.Error) -> (Cardinal, Time.Instant) in
            try Tried.insert { row }.execute(connection)
            guard
                let limit = try kept.select({ $0[keyPath: Tried.limit] }).fetch.one(connection),
                let due = try kept.select({ $0[keyPath: Tried.scheduled] }).fetch.one(connection)
            else { throw .decoding("the row that was inserted is not there") }
            return (limit, due)
        }
        func isDue(at moment: Time.Instant) throws(Lease.Refusal) -> Bool {
            try Lease.Refusal.database { () throws(ISO.`9075`.`3`.Error) in try kept.due(at: moment).fetch.exists(connection) }
        }
        laws.expect("a row is not due before the moment it is scheduled", try isDue(at: due - .seconds(1)), false)
        laws.expect("a row is due from the moment it is scheduled", try isDue(at: due), true)
        try Lease.Refusal.database { () throws(ISO.`9075`.`3`.Error) in try kept.hold(until: due + .seconds(60)).execute(connection) }
        laws.expect("a hold does not move the moment a row is scheduled", try isDue(at: due), true)

        var number: Cardinal = 0
        var moment = due
        var next: Time.Instant? = due
        while number < limit, next != nil {
            number = number.add.saturating(.one)
            moment = moment.advanced(by: .seconds(10))
            let key = row.primaryKey
            let count = number
            _ = try Tried.record(count, of: key, verdict: .rejected, delay: .seconds(5), at: moment, on: connection) { given in
                next = given
                return attempt(count, given)
            }
        }
        laws.expect("a row is attempted up to its limit, and not further", number, limit)
        laws.expect("the last attempt of a row sets no next moment", next, nil)
        laws.expect("a row that had its last attempt is not due", try isDue(at: moment + .seconds(1_000)), false)
        return laws.violations
    }

    public static func attempted<Made: Lease.Attempt>(
        _ attempt: Made,
        number: Cardinal,
        of key: Made.Row.PrimaryKey.QueryOutput,
        next: Time.Instant?,
        on connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable
    ) throws(ISO.`9075`.`3`.Error) -> [SQL_Test_Support::Laws.Violation] {
        let laws = SQL_Test_Support::Laws.Collector()
        try Made.insert { attempt }.execute(connection)
        let row = Made.Row.PrimaryKey(output: key)
        let kept = try Made.where { $0[keyPath: Made.row].eq(row) && $0[keyPath: Made.number].eq(#bind(number)) }
            .select { $0[keyPath: Made.next] }
            .fetch.all(connection)
        laws.expect("an attempt is found by its row and its number, with its next moment", kept, [next])
        return laws.violations
    }
}
