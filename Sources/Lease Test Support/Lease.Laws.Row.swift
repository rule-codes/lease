import Lease
import SQL

extension Lease.Laws {
    @Table("leaseLawRows")
    struct Row: SQL::SQL.Table, Lease.Attempted, Swift.Equatable, Swift.Sendable {
        typealias Attempt = Lease.Laws.Attempt

        let id: Swift.String
        @Column(as: Lease.Stamp.self) let due: Time.Instant
        let attempts: Cardinal
        @Column(as: Lease.Stamp.self) let held: Time.Instant

        static var expiry: KeyPath<Definition, SQL.Columns.Stored<Self, Lease.Stamp>> { \.held }

        static var limit: KeyPath<Definition, SQL.Columns.Stored<Self, Cardinal>> { \.attempts }

        static var scheduled: KeyPath<Definition, SQL.Columns.Stored<Self, Lease.Stamp>> { \.due }
    }
}
