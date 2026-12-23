public enum Lease {}

extension Lease {
    public static var free: Time.Instant { .init(secondsSinceUnixEpoch: 0) }
}
