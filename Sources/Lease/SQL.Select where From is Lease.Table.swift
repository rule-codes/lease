public import SQL

extension SQL.Select where Columns == (), From: Lease.Table, Joins == () {
    public func take(at moment: Time.Instant, until end: Time.Instant, limit: Cardinal) -> SQL.UpdateOf<From> {
        let picked = self.where { $0[keyPath: From.expiry] >= Lease.Stamp(Lease.free) && $0[keyPath: From.expiry] <= Lease.Stamp(moment) }
            .limit(Swift.Int(clamping: limit))
            .select { $0.primaryKey }
        return From.where { $0.primaryKey.in(picked) }.free(at: moment).hold(until: end)
    }
}
