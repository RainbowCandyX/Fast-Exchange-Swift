import SwiftUI
import FastExchangeCore

struct ContentView: View {
    @State private var vm = ExchangeViewModel()

    var body: some View {
        VStack(spacing: 0) {
            // Language Picker
            Picker("", selection: $vm.language) {
                ForEach(AppLanguage.allCases, id: \.self) { lang in
                    Text(lang.rawValue).tag(lang)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .padding(.top, 12)
            .padding(.bottom, 8)

            Form {
                // Input Section
                Section(vm.inputSectionTitle) {
                    Picker(vm.currencyLabel, selection: $vm.selectedCurrency) {
                        ForEach(ExchangeViewModel.currencies, id: \.self) { currency in
                            Text(currency).tag(currency)
                        }
                    }

                    HStack {
                        Text(vm.amountLabel)
                        Spacer()
                        TextField(vm.amountPlaceholder, text: $vm.amountText)
                            .multilineTextAlignment(.trailing)
                            .textFieldStyle(.plain)
                            .frame(maxWidth: 200)
                    }
                }

                // Results Section
                Section(vm.resultsSectionTitle) {
                    ForEach(vm.results, id: \.currency) { item in
                        HStack {
                            Text(item.currency)
                                .fontWeight(.medium)
                            Spacer()
                            Text(item.value)
                                .font(.system(.body, design: .monospaced))
                                .foregroundStyle(item.value == "—" ? .secondary : .primary)
                        }
                    }
                }

                // Status
                Section {
                    HStack {
                        Text(vm.statusText)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Spacer()
                        Button(vm.language == .zh ? "刷新" : "Refresh") {
                            Task { await vm.fetchRates() }
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                        .disabled(vm.isFetching)
                    }
                }
            }
            .formStyle(.grouped)
        }
        .frame(width: 420, height: 520)
        .task {
            await vm.fetchRates()
        }
    }
}

#Preview {
    ContentView()
}
