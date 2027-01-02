public import Lease
import SQL
public import SQL_Test_Support

extension Lease {
    public enum Laws {}
}

extension Lease.Laws {
    public static func violations(
        of database: some ISO.`9075`.`3`.Database
    ) async throws(Lease.Refusal) -> [SQL_Test_Support::Laws.Violation] {
        let laws = SQL_Test_Support::Laws.Collector()
        guard await laws.attempt("the law tables are made", { try await install(database) }) != nil else { return laws.violations }
        try await keeping(database, laws)
        try await taking(database, laws)
        try await attempts(database, laws)
        try await racing(database, laws)
        try await withdrawing(database, laws)
        return laws.violations
    }
}
