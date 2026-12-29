public import ISO_9075_3
public import SQL

extension Lease.Attempted {
    public static func record(
        _ number: Cardinal,
        of key: PrimaryKey.QueryOutput,
        verdict: Lease.Verdict,
        delay: Swift.Duration,
        at moment: Time.Instant,
        on connection: borrowing some ISO.`9075`.`3`.Connection & ~Copyable & ~Escapable,
        attempt: (_ next: Time.Instant?) -> Attempt
    ) throws(Lease.Refusal) -> Attempt {
        let key = PrimaryKey(output: key)
        let row = Self.where { $0.primaryKey.eq(key) }
        let limit = try Lease.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
            try row.where { $0[keyPath: Self.expiry] >= Lease.Stamp(Lease.free) }.hold(until: Lease.free).returning { $0[keyPath: Self.limit] }.fetch.one(connection)
        }
        guard let limit else { throw .notFound }
        let expected = try Lease.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
            try row.where { $0.number.eq(#bind(number)) && !$0.concluded }.fetch.exists(connection)
        }
        guard expected else { throw .misnumbered(number) }
        let next: Time.Instant? = verdict == .accepted || number >= limit ? nil : moment.ceiled(to: Time.Second.self, after: delay)
        let made = attempt(next)
        try Lease.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
            try Attempt.insert { made }.execute(connection)
        }
        return made
    }
}
