import Foundation

public struct ExchangeRateResponse: Decodable, Sendable {
    public let rates: [String: Double]
    public let time_last_update_unix: TimeInterval
}

public actor ExchangeRateService {
    public static let shared = ExchangeRateService()

    private let url = URL(string: "https://open.er-api.com/v6/latest/USD")!

    public func fetchRates() async throws -> ExchangeRateResponse {
        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONDecoder().decode(ExchangeRateResponse.self, from: data)
    }
}
