extension Time.Instant {
    init(wholeSecondAfter delay: Swift.Duration, from moment: Time.Instant) {
        let second: Int128 = 1_000_000_000_000_000_000
        let start = Int128(moment.seconds) * second + Int128(moment.nanoseconds) * 1_000_000_000
        let (sum, overflow) = start.addingReportingOverflow(delay.attoseconds)
        let end = overflow ? (delay.attoseconds < 0 ? Int128.min : Int128.max) : sum
        let (quotient, remainder) = end.quotientAndRemainder(dividingBy: second)
        self.init(secondsSinceUnixEpoch: Swift.Int64(clamping: remainder > 0 ? quotient + 1 : quotient))
    }
}
