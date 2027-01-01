import Lease
import Lease_Test_Support
import PostgreSQL
import PostgreSQL_SQL
import PostgreSQL_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

@Suite(.hang) struct `Lease.Laws Tests` {
    @Test(.postgreSQL())
    func `the lease keeps its laws on PostgreSQL`() async throws {
        let database = try PostgreSQL.Test.Database.database
        _ = try await database.execute("DROP SCHEMA public CASCADE")
        _ = try await database.execute("CREATE SCHEMA public")
        let violations = try await Lease.Laws.violations(of: database)
        #expect(violations == [])
    }
}
