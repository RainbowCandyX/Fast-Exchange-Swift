import Foundation

/// Platform-independent exchange calculation engine for CLI usage.
public struct ExchangeEngine: Sendable {
    public static let currencies = ["USD", "EUR", "AED", "CNY", "HKD", "TWD"]

    public static let defaultRates: [String: Double] = [
        "USD": 1.00,
        "EUR": 0.86,
        "AED": 3.67,
        "CNY": 6.90,
        "HKD": 7.81,
        "TWD": 32.00,
    ]

    public var ratesToUSD: [String: Double]
    public var lastUpdateTime: Date?

    public init(rates: [String: Double] = defaultRates) {
        self.ratesToUSD = rates
    }

    public mutating func updateRates(from response: ExchangeRateResponse) {
        for currency in Self.currencies {
            if let rate = response.rates[currency] {
                ratesToUSD[currency] = rate
            }
        }
        lastUpdateTime = Date(timeIntervalSince1970: response.time_last_update_unix)
    }

    public func convert(amount: Double, from sourceCurrency: String) -> [(currency: String, value: String)] {
        guard amount > 0 else {
            return Self.currencies.map { ($0, "—") }
        }
        let fromRate = ratesToUSD[sourceCurrency] ?? 1.0
        let amountInUSD = amount / fromRate
        return Self.currencies.map { currency in
            let targetRate = ratesToUSD[currency] ?? 1.0
            let result = amountInUSD * targetRate
            return (currency, String(format: "%.5f", result))
        }
    }
}
