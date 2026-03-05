import Foundation
import FastExchangeCore

// MARK: - CLI Currency Exchange Tool (macOS & Windows)

let currencies = ExchangeEngine.currencies

func printLocalized(_ zh: String, _ en: String, language: String) {
    print(language == "zh" ? zh : en)
}

func printSeparator() {
    print(String(repeating: "─", count: 45))
}

func printResults(_ results: [(currency: String, value: String)], language: String) {
    printSeparator()
    let header = language == "zh" ? "  货币      换算结果" : "  Currency  Result"
    print(header)
    printSeparator()
    for item in results {
        let curr = item.currency.padding(toLength: 8, withPad: " ", startingAt: 0)
        print("  \(curr)  \(item.value)")
    }
    printSeparator()
}

func printStatus(_ engine: ExchangeEngine, language: String) {
    if let time = engine.lastUpdateTime {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        formatter.timeZone = .current
        let timeStr = formatter.string(from: time)
        printLocalized("  汇率更新时间: \(timeStr)", "  Rates updated: \(timeStr)", language: language)
    } else {
        printLocalized("  使用默认汇率", "  Using default rates", language: language)
    }
}

func printMenu(language: String) {
    print()
    printLocalized("快速汇率换算 (CLI)", "Fast Exchange (CLI)", language: language)
    printSeparator()
    printLocalized("命令:", "Commands:", language: language)
    printLocalized("  [数字]        - 输入金额进行换算", "  [number]      - Enter amount to convert", language: language)
    printLocalized("  c [货币代码]  - 切换源货币 (如: c EUR)", "  c [code]      - Change source currency (e.g., c EUR)", language: language)
    printLocalized("  r             - 刷新汇率", "  r             - Refresh rates", language: language)
    printLocalized("  l             - 切换语言", "  l             - Toggle language", language: language)
    printLocalized("  q             - 退出", "  q             - Quit", language: language)
    printSeparator()
}

// MARK: - Main

var engine = ExchangeEngine()
var selectedCurrency = "USD"
var language = "zh"
var lastAmount: Double?

// Fetch rates on startup
print(language == "zh" ? "正在获取汇率..." : "Fetching rates...")
do {
    let response = try await ExchangeRateService.shared.fetchRates()
    engine.updateRates(from: response)
    printLocalized("汇率获取成功!", "Rates fetched successfully!", language: language)
} catch {
    printLocalized("获取失败，使用默认汇率", "Fetch failed, using default rates", language: language)
}

printMenu(language: language)
printLocalized("当前源货币: \(selectedCurrency)", "Current source: \(selectedCurrency)", language: language)
printStatus(engine, language: language)
print()

// Main loop
while true {
    let prompt = language == "zh" ? "[\(selectedCurrency)] 请输入> " : "[\(selectedCurrency)] Enter> "
    print(prompt, terminator: "")

    #if os(Windows)
    guard let line = readLine(strippingNewline: true) else { break }
    #else
    guard let line = readLine() else { break }
    #endif

    let input = line.trimmingCharacters(in: .whitespaces)
    if input.isEmpty { continue }

    // Quit
    if input.lowercased() == "q" {
        printLocalized("再见!", "Goodbye!", language: language)
        break
    }

    // Toggle language
    if input.lowercased() == "l" {
        language = language == "zh" ? "en" : "zh"
        printMenu(language: language)
        printLocalized("当前源货币: \(selectedCurrency)", "Current source: \(selectedCurrency)", language: language)
        printStatus(engine, language: language)
        print()
        continue
    }

    // Refresh rates
    if input.lowercased() == "r" {
        printLocalized("正在获取汇率...", "Fetching rates...", language: language)
        do {
            let response = try await ExchangeRateService.shared.fetchRates()
            engine.updateRates(from: response)
            printLocalized("汇率获取成功!", "Rates fetched successfully!", language: language)
            printStatus(engine, language: language)
        } catch {
            printLocalized("获取失败: \(error.localizedDescription)", "Fetch failed: \(error.localizedDescription)", language: language)
        }
        // Re-calculate if we had a previous amount
        if let amount = lastAmount {
            let results = engine.convert(amount: amount, from: selectedCurrency)
            printResults(results, language: language)
        }
        print()
        continue
    }

    // Change currency
    if input.lowercased().hasPrefix("c ") {
        let code = String(input.dropFirst(2)).trimmingCharacters(in: .whitespaces).uppercased()
        if currencies.contains(code) {
            selectedCurrency = code
            printLocalized("源货币已切换为: \(code)", "Source currency changed to: \(code)", language: language)
            if let amount = lastAmount {
                let results = engine.convert(amount: amount, from: selectedCurrency)
                printResults(results, language: language)
            }
        } else {
            printLocalized("无效货币代码。支持: \(currencies.joined(separator: ", "))",
                          "Invalid currency. Supported: \(currencies.joined(separator: ", "))", language: language)
        }
        print()
        continue
    }

    // Convert amount
    if let amount = Double(input) {
        lastAmount = amount
        let results = engine.convert(amount: amount, from: selectedCurrency)
        printResults(results, language: language)
        print()
    } else {
        printLocalized("无效输入，请输入数字或命令", "Invalid input. Enter a number or command.", language: language)
        print()
    }
}
