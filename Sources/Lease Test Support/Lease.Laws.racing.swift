import Lease
import SQL
import SQL_Test_Support

extension Lease.Laws {
    static func racing(
        _ database: some ISO.`9075`.`3`.Database,
        _ laws: SQL_Test_Support::Laws.Collector
    ) async throws(Lease.Refusal) {
        let (rounds, size) = (40, 16)
        var twice: Swift.Set<Swift.String> = []
        var missed: Swift.Set<Swift.String> = []
        for round in 0..<rounds {
            let seconds = 10_000 + Swift.Int64(round) * 1_000
            var added: Swift.Set<Swift.String> = []
            for index in 0..<size {
                let id = "race_\(round)_\(index)"
                try await add(id, due: seconds, limit: 1, to: database)
                added.insert("\(id)#1")
            }
            async let first = taken(at: seconds, from: database)
            async let second = taken(at: seconds, from: database)
            let (one, two) = await (first, second)
            let ours = (try one.get() + two.get()).filter(added.contains)
            twice.formUnion(Swift.Dictionary(grouping: ours) { $0 }.filter { $0.value.count > 1 }.keys)
            missed.formUnion(added.subtracting(ours))
            for entry in Swift.Set(ours) {
                _ = try await record(1, of: Swift.String(entry.dropLast(2)), .accepted, at: seconds, in: database)
            }
        }
        laws.expect("two takers at once never take the same row", twice, [])
        laws.expect("two takers at once take every due row between them", missed, [])
    }

    static func taken(
        at seconds: Swift.Int64,
        from database: some ISO.`9075`.`3`.Database
    ) async -> Swift.Result<[Swift.String], Lease.Refusal> {
        do throws(Lease.Refusal) {
            return .success(try await take(at: seconds, limit: 1_000, from: database))
        } catch {
            return .failure(error)
        }
    }
}
