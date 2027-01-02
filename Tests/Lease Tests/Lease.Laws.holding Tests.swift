import ISO_9075_3
import Lease
import Lease_Test_Support
import SQL_Test_Support
import SQLite
import SQLite_SQL
import Standard_Library_Extensions_Test_Support
import Testing

@Table("jobs")
struct Job: SQL::SQL.Table, Lease.Attempted, Equatable, Sendable {
    typealias Attempt = Trial

    let id: String
    @Column(as: Lease.Stamp.self) let due: Time.Instant
    let most: Cardinal

    static var expiry: KeyPath<Definition, SQL.Columns.Stored<Self, Lease.Stamp>> { \.due }

    static var limit: KeyPath<Definition, SQL.Columns.Stored<Self, Cardinal>> { \.most }

    static var scheduled: KeyPath<Definition, SQL.Columns.Stored<Self, Lease.Stamp>> { \.due }
}

@Table("trials")
struct Trial: SQL::SQL.Table, Lease.Attempt, Equatable {
    typealias Row = Job

    let job: String
    let count: Cardinal
    let order: Cardinal
    @Column(as: Lease.Stamp?.self) let resumes: Time.Instant?

    static var row: KeyPath<Definition, SQL.Columns.Stored<Self, String>> { \.job }

    static var number: KeyPath<Definition, SQL.Columns.Stored<Self, Cardinal>> { \.order }

    static var next: KeyPath<Definition, SQL.Columns.Stored<Self, Lease.Stamp?>> { \.resumes }
}

@Suite(.hang) struct `Lease.Laws.holding Tests` {
    static func database() async throws -> SQLite.Database {
        let database = try SQLite.Database()
        _ = try await database.execute(#"CREATE TABLE "jobs" ("id" TEXT PRIMARY KEY, "due" BIGINT NOT NULL, "most" BIGINT NOT NULL)"#)
        _ = try await database.execute(#"CREATE TABLE "trials" ("job" TEXT NOT NULL, "count" BIGINT NOT NULL, "order" BIGINT NOT NULL, "resumes" BIGINT)"#)
        return database
    }

    @Test func `a table whose hold is the moment of its schedule breaks the laws of a held row and of an attempted one`() async throws {
        let job = Job(id: "a", due: SQL_Test_Support::Laws.instant(5_000), most: 2)
        let held = try await Self.database().write { connection throws(ISO.`9075`.`3`.Error) in try Lease.Laws.holding(job, on: connection) }
        #expect(held.map(\.law) == ["a row that is not held is free"])
        let tried = try await Self.database().write(lifting: Lease.Refusal.self) { connection throws(Lease.Refusal) in
            try Lease.Laws.attempting(job, on: connection) { number, next in Trial(job: "a", count: number, order: number, resumes: next) }
        }
        #expect(tried.map(\.law) == ["a hold does not move the moment a row is scheduled"])
    }

    @Test func `an attempt whose number is another column breaks the laws of an attempt`() async throws {
        let next = SQL_Test_Support::Laws.instant(7)
        let right = Trial(job: "a", count: 9, order: 1, resumes: next)
        let wrong = Trial(job: "b", count: 1, order: 9, resumes: next)
        let database = try await Self.database()
        let kept = try await database.write { connection throws(ISO.`9075`.`3`.Error) in
            try Lease.Laws.attempted(right, number: 1, of: "a", next: next, on: connection)
        }
        #expect(kept == [])
        let lost = try await database.write { connection throws(ISO.`9075`.`3`.Error) in
            try Lease.Laws.attempted(wrong, number: 1, of: "b", next: next, on: connection)
        }
        #expect(lost.map(\.law) == ["an attempt is found by its row and its number, with its next moment"])
    }
}
