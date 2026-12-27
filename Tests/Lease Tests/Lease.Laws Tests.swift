import Foundation
import ISO_9075_3
import Lease
import Lease_Test_Support
import PostgreSQL
import PostgreSQL_SQL
import PostgreSQL_Test_Support
import SQLite
import SQLite_SQL
import Testing

@Suite(.timeLimit(.minutes(5))) struct `Lease.Laws Tests` {
    @Test func `the lease keeps its laws on SQLite`() async throws {
        let violations = try await Lease.Laws.violations(of: try SQLite.Database())
        #expect(violations == [])
    }

    @Test func `a database that cannot serve the lease refuses it as unavailable`() async throws {
        let database = try SQLite.Database()
        let thrown = await #expect(throws: ISO.`9075`.`3`.Error.self) {
            _ = try await database.execute("SELECT 1 FROM missing")
        }
        #expect(Lease.Refusal(try #require(thrown)) == .unavailable)
    }

    @Test(.enabled(if: ProcessInfo.processInfo.environment["POSTGRES_HOST"] != nil), .postgreSQL(configuration: .test))
    func `the lease keeps its laws on PostgreSQL`() async throws {
        let database = PostgreSQL.Test.Database.database
        _ = try await database.execute("DROP SCHEMA public CASCADE")
        _ = try await database.execute("CREATE SCHEMA public")
        let violations = try await Lease.Laws.violations(of: database)
        #expect(violations == [])
    }
}
