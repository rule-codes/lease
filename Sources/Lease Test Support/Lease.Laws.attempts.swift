import Lease
import SQL
import SQL_Test_Support

extension Lease.Laws {
    static func attempts(
        _ database: some ISO.`9075`.`3`.Database,
        _ laws: SQL_Test_Support::Laws.Collector
    ) async throws(Lease.Refusal) {
        laws.expect(
            "an attempt that is not the next one is refused",
            await SQL_Test_Support::Laws.refusal { () async throws(Lease.Refusal) in _ = try await record(2, of: "a", .rejected, at: 171, in: database) },
            "misnumbered(2)"
        )
        laws.expect("a refused attempt is not kept", try await kept(of: "a", in: database), [])
        laws.expect("a refused attempt leaves the row held", try await take(at: 172, from: database), [])
        laws.expect(
            "an attempt of a row that is not kept is not found",
            await SQL_Test_Support::Laws.refusal { () async throws(Lease.Refusal) in _ = try await record(1, of: "none", .rejected, at: 171, in: database) },
            "notFound"
        )

        let one = try await record(1, of: "a", .rejected, at: 180, in: database)
        laws.expect("a rejected attempt sets the next moment after the delay", one.resumes, SQL_Test_Support::Laws.instant(190))
        laws.expect("a recorded attempt lets the row go, but not before its next moment", try await take(at: 189, from: database), [])
        laws.expect("a row is taken again from its next moment, for the next attempt", try await take(at: 190, from: database), ["a#2"])
        let two = try await record(2, of: "a", .rejected, at: 191, in: database)
        let three = try await record(3, of: "a", .rejected, at: 205, in: database)
        laws.expect("the last attempt allowed sets no next moment", three.resumes, nil)
        laws.expect("the attempts of a row are kept in their order", try await kept(of: "a", in: database), [one, two, three])
        laws.expect(
            "no attempt is taken after the last",
            await SQL_Test_Support::Laws.refusal { () async throws(Lease.Refusal) in _ = try await record(4, of: "a", .rejected, at: 300, in: database) },
            "misnumbered(4)"
        )

        let done = try await record(1, of: "b", .accepted, at: 200, in: database)
        laws.expect("an accepted attempt sets no next moment", done.resumes, nil)
        laws.expect(
            "no attempt is taken after an accepted one",
            await SQL_Test_Support::Laws.refusal { () async throws(Lease.Refusal) in _ = try await record(2, of: "b", .rejected, at: 201, in: database) },
            "misnumbered(2)"
        )
        laws.expect("a row that had its last attempt is not taken", try await take(at: 400, from: database), ["c#1"])

        try await add("fraction", due: 400, to: database)
        let fraction = try await record(1, of: "fraction", .rejected, at: 400, delay: .milliseconds(1_500), in: database)
        laws.expect("a delay with a fraction of a second is rounded up to the next second", fraction.resumes, SQL_Test_Support::Laws.instant(402))
        try await add("far", due: 400, to: database)
        let far = try await record(1, of: "far", .rejected, at: 400, delay: .seconds(Swift.Int64.max - 1), in: database)
        laws.expect("a delay past the last moment ends at that moment", far.resumes, SQL_Test_Support::Laws.instant(Swift.Int64.max))
    }
}
