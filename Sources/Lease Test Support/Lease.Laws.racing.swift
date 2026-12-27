import Lease
import SQL
import SQL_Test_Support

extension Lease.Laws {
    static func racing(
        _ database: some ISO.`9075`.`3`.Database,
        _ laws: SQL_Test_Support::Laws.Collector
    ) async throws(Lease.Refusal) {
        var twice: Swift.Set<Swift.String> = []
        var missed: Swift.Set<Swift.String> = []
        for seconds in stride(from: Swift.Int64(10_000), to: 50_000, by: 1_000) {
            var added: Swift.Set<Swift.String> = []
            for index in 0..<16 {
                let id = "race_\(seconds)_\(index)"
                try await add(id, due: seconds, limit: 1, to: database)
                added.insert("\(id)#1")
            }
            async let first = taken(at: seconds, from: database)
            async let second = taken(at: seconds, from: database)
            var ours: [Swift.String] = []
            for taken in await [first, second] {
                switch taken {
                case .success(let entries): ours.append(contentsOf: entries.filter(added.contains))
                case .failure(let refusal): throw refusal
                }
            }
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
