public enum Lease {}

extension Lease {
    public static var free: Time.Instant { .init(secondsSinceUnixEpoch: 0) }

    public static var withdrawn: Time.Instant { .init(secondsSinceUnixEpoch: -1) }
}
