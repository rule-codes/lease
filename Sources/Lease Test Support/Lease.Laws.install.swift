import Lease
import SQL

extension Lease.Laws {
    static func install<Database: ISO.`9075`.`3`.Database>(_ database: Database) async throws(ISO.`9075`.`3`.Error) {
        try await database.write { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) in
            try #sql(
                """
                CREATE TABLE "leaseLawRows" (
                    "id" TEXT NOT NULL PRIMARY KEY,
                    "due" BIGINT NOT NULL,
                    "attempts" BIGINT NOT NULL,
                    "held" BIGINT NOT NULL
                )
                """,
                as: Void.self
            ).execute(connection)
            try #sql(
                """
                CREATE TABLE "leaseLawAttempts" (
                    "message" TEXT NOT NULL,
                    "ordinal" BIGINT NOT NULL,
                    "resumes" BIGINT,
                    PRIMARY KEY ("message", "ordinal")
                )
                """,
                as: Void.self
            ).execute(connection)
        }
    }
}
