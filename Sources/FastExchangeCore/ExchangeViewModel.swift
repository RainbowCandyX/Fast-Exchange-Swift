import Foundation

public enum AppLanguage: String, CaseIterable, Sendable {
    case zh = "简体中文"
    case en = "English"
}

#if canImport(Observation)
import Observation

@available(macOS 14, *)
@Observable
@MainActor
public final class ExchangeViewModel {
    public static let currencies = ["USD", "EUR", "AED", "CNY", "HKD", "TWD"]

    public static let defaultRates: [String: Double] = [
        "USD": 1.00,
        "EUR": 0.86,
        "AED": 3.67,
        "CNY": 6.90,
        "HKD": 7.81,
        "TWD": 32.00,
    ]

    public var selectedCurrency = "USD"
    public var amountText = ""
    public var language: AppLanguage = .zh
    public var ratesToUSD: [String: Double] = defaultRates
    public var lastUpdateTime: Date?
    public var isFetching = false

    public init() {}

    public var results: [(currency: String, value: String)] {
        guard let amount = Double(amountText), amount > 0 else {
            return Self.currencies.map { ($0, "—") }
        }
        let fromRate = ratesToUSD[selectedCurrency] ?? 1.0
        let amountInUSD = amount / fromRate
        return Self.currencies.map { currency in
            let targetRate = ratesToUSD[currency] ?? 1.0
            let result = amountInUSD * targetRate
            return (currency, String(format: "%.5f", result))
        }
    }

    // MARK: - Localized Strings

    public var navigationTitle: String {
        language == .zh ? "快速汇率换算" : "Fast Exchange"
    }

    public var inputSectionTitle: String {
        language == .zh ? "输入" : "Input"
    }

    public var currencyLabel: String {
        language == .zh ? "货币" : "Currency"
    }

    public var amountLabel: String {
        language == .zh ? "金额" : "Amount"
    }

    public var amountPlaceholder: String {
        ""
    }

    public var resultsSectionTitle: String {
        language == .zh ? "转换结果" : "Results"
    }

    public var statusText: String {
        if isFetching {
            return language == .zh ? "正在获取汇率..." : "Fetching rates..."
        }
        guard let time = lastUpdateTime else {
            return language == .zh ? "使用默认汇率" : "Using default rates"
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        formatter.timeZone = .current
        let timeStr = formatter.string(from: time)
        return language == .zh ? "汇率更新时间: \(timeStr)" : "Rates updated: \(timeStr)"
    }

    // MARK: - Networking

    public func fetchRates() async {
        isFetching = true
        defer { isFetching = false }
        do {
            let response = try await ExchangeRateService.shared.fetchRates()
            for currency in Self.currencies {
                if let rate = response.rates[currency] {
                    ratesToUSD[currency] = rate
                }
            }
            lastUpdateTime = Date(timeIntervalSince1970: response.time_last_update_unix)
        } catch {
            // Keep default rates on failure
        }
    }
}
#endif
