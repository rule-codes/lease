import Lease
import SQL
import SQL_Test_Support

extension Lease.Laws {
    static func due(at moment: Time.Instant) -> SQL.SelectOf<Row> {
        Row.where { !$0.concluded && ($0.resumption ?? $0.due) <= Lease.Stamp(moment) }.order { ($0.due, $0.id) }
    }

    static func add<Database: ISO.`9075`.`3`.Database>(
        _ id: Swift.String,
        due: Swift.Int64,
        limit: Cardinal = 3,
        to database: Database
    ) async throws(Lease.Refusal) {
        let row = Row(id: id, due: SQL_Test_Support::Laws.instant(due), attempts: limit, held: Lease.free)
        try await database.write(as: Lease.Refusal.self) { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) in
            try Row.insert { row }.execute(connection)
        }
    }

    static func take<Database: ISO.`9075`.`3`.Database>(
        at seconds: Swift.Int64,
        limit: Cardinal = 100,
        from database: Database
    ) async throws(Lease.Refusal) -> [Swift.String] {
        let moment = SQL_Test_Support::Laws.instant(seconds)
        return try await database.write(as: Lease.Refusal.self) { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) in
            let taken = try due(at: moment)
                .take(at: moment, until: moment.advanced(by: .seconds(60)), limit: limit)
                .returning { $0.id }
                .fetch.all(connection)
            let rows = try Row.where { $0.id.in(taken) }.order { ($0.due, $0.id) }.select { ($0.id, $0.number) }.fetch.all(connection, maximum: limit)
            return rows.map { "\($0.0)#\($0.1)" }
        }
    }

    static func record<Database: ISO.`9075`.`3`.Database>(
        _ number: Cardinal,
        of id: Swift.String,
        _ verdict: Lease.Verdict,
        at seconds: Swift.Int64,
        in database: Database
    ) async throws(Lease.Refusal) -> Attempt {
        let moment = SQL_Test_Support::Laws.instant(seconds)
        return try await database.write(lifting: Lease.Refusal.self) { (connection: borrowing Database.Connection) throws(Lease.Refusal) in
            try Row.record(number, of: id, verdict: verdict, delay: .seconds(10), at: moment, on: connection) { next in
                Attempt(message: id, ordinal: number, resumes: next)
            }
        }
    }

    static func kept<Database: ISO.`9075`.`3`.Database>(of id: Swift.String, in database: Database) async throws(Lease.Refusal) -> [Attempt] {
        try await database.read(as: Lease.Refusal.self) { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) in
            try Attempt.where { $0.message.eq(id) }.order { $0.ordinal }.fetch.all(connection, maximum: 100)
        }
    }
}
