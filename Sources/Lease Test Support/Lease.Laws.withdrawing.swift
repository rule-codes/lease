import Lease
import SQL
import SQL_Test_Support

extension Lease.Laws {
    static func withdrawing(
        _ database: some ISO.`9075`.`3`.Database,
        _ laws: SQL_Test_Support::Laws.Collector
    ) async throws(Lease.Refusal) {
        try await add("gone", due: 60_000, to: database)
        try await add("stays", due: 60_000, to: database)
        try await withdraw("gone", in: database)
        let taken = try await take(at: 60_000, from: database)
        laws.expect("a row that is not withdrawn is still taken", taken.contains("stays#1"), true)
        laws.expect("a withdrawn row is not taken", taken.contains("gone#1"), false)
        laws.expect(
            "an attempt of a withdrawn row is not found",
            await SQL_Test_Support::Laws.refusal { () async throws(Lease.Refusal) in _ = try await record(1, of: "gone", .rejected, at: 60_001, in: database) },
            "notFound"
        )
        laws.expect("a withdrawn row keeps no attempt", try await kept(of: "gone", in: database), [])
        laws.expect("a withdrawn row stays withdrawn, and no other row is", try await withdrawn(in: database), ["gone"])
    }

    static func withdraw<Database: ISO.`9075`.`3`.Database>(_ id: Swift.String, in database: Database) async throws(Lease.Refusal) {
        try await database.write(as: Lease.Refusal.self) { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) in
            try Row.where { $0.id.eq(id) }.withdraw().execute(connection)
        }
    }

    static func withdrawn<Database: ISO.`9075`.`3`.Database>(in database: Database) async throws(Lease.Refusal) -> [Swift.String] {
        try await database.read(as: Lease.Refusal.self) { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) in
            try Row.withdrawn.fetch.all(connection, maximum: 100).map(\.id)
        }
    }
}
