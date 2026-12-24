import Lease
import SQL
import SQL_Test_Support

extension Lease.Laws {
    static func taking(
        _ database: some ISO.`9075`.`3`.Database,
        _ laws: SQL_Test_Support::Laws.Collector
    ) async throws(Lease.Refusal) {
        laws.expect("nothing is taken where there is no row", try await take(at: 100, from: database), [])
        try await add("b", due: 90, to: database)
        try await add("a", due: 90, to: database)
        try await add("c", due: 80, to: database)
        try await add("later", due: 500, to: database)
        laws.expect("no row is taken beyond the limit asked", try await take(at: 100, limit: 1, from: database), ["c#1"])
        laws.expect("due rows are taken in the caller's order, and a row that is not due is not taken", try await take(at: 101, from: database), ["a#1", "b#1"])
        laws.expect("a held row is not taken again", try await take(at: 120, from: database), [])
        laws.expect("a hold ends by itself, and the attempt keeps its number", try await take(at: 170, from: database), ["c#1", "a#1", "b#1"])
    }
}
