import Lease
import SQL
import SQL_Test_Support

extension Lease.Laws {
    static func keeping<Database: ISO.`9075`.`3`.Database>(
        _ database: Database,
        _ laws: SQL_Test_Support::Laws.Collector
    ) async throws(Lease.Refusal) {
        let free = Row(id: "free", due: SQL_Test_Support::Laws.instant(90), attempts: 3, held: Lease.free)
        let tried = Row(id: "tried", due: SQL_Test_Support::Laws.instant(90), attempts: 3, held: Lease.free)
        let next = SQL_Test_Support::Laws.instant(120)
        let found: [SQL_Test_Support::Laws.Violation]
        do throws(ISO.`9075`.`3`.Failure<Lease.Refusal>) {
            found = try await database.withRollback { (connection: borrowing Database.Connection) throws(Lease.Refusal) in
                let kept = try Lease.Refusal.database { () throws(ISO.`9075`.`3`.Error) in
                    try holding(free, on: connection)
                        + attempted(Attempt(message: "kept", ordinal: 1, resumes: next), number: 1, of: "kept", next: next, on: connection)
                }
                return try kept + attempting(tried, on: connection) { number, next in Attempt(message: "tried", ordinal: number, resumes: next) }
            }
        } catch {
            throw Lease.Refusal(error)
        }
        for violation in found { laws.record(violation.law, expected: violation.expected, actual: violation.actual) }
    }
}
