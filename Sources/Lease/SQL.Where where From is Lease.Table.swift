public import SQL

extension SQL.Where where From: Lease.Table {
    public func free(at moment: Time.Instant) -> Self {
        self.where { $0[keyPath: From.expiry] >= Lease.Stamp(Lease.free) && $0[keyPath: From.expiry] <= Lease.Stamp(moment) }
    }

    public func hold(until end: Time.Instant) -> SQL.UpdateOf<From> {
        update { $0[dynamicMember: From.expiry] = #bind(end) }
    }

    public func withdraw() -> SQL.UpdateOf<From> {
        hold(until: Lease.withdrawn)
    }
}
