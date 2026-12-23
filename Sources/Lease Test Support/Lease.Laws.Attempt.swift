import Lease
import SQL

extension Lease.Laws {
    @Table("leaseLawAttempts")
    struct Attempt: SQL::SQL.Table, Lease.Attempt, Swift.Equatable {
        typealias Row = Lease.Laws.Row

        let message: Swift.String
        let ordinal: Cardinal
        @Column(as: Lease.Stamp?.self) let resumes: Time.Instant?

        static var row: KeyPath<Definition, SQL.Columns.Stored<Self, Swift.String>> { \.message }

        static var number: KeyPath<Definition, SQL.Columns.Stored<Self, Cardinal>> { \.ordinal }

        static var next: KeyPath<Definition, SQL.Columns.Stored<Self, Lease.Stamp?>> { \.resumes }
    }
}
