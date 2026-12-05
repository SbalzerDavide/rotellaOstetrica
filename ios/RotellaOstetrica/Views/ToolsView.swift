import SwiftUI

struct ToolsView: View {
    @Environment(PregnancyStore.self) private var store
    var onSetReference: () -> Void

    var body: some View {
        @Bindable var store = store

        NavigationStack {
            Group {
                if store.hasPregnancy {
                    List {
                        Section {
                            DatePicker("Data", selection: $store.targetDate, displayedComponents: .date)
                            if let age = store.gestationalAge(on: store.targetDate) {
                                LabeledContent("Epoca gestazionale") {
                                    if age.isBeforeConception {
                                        Text("Prima dell'inizio")
                                    } else {
                                        Text(age.compact)
                                            .font(.headline)
                                            .monospacedDigit()
                                            .contentTransition(.numericText())
                                            .accessibilityLabel(Text("\(age.weeks) settimane e \(age.days) giorni"))
                                    }
                                }
                            }
                        } header: {
                            Text("Epoca gestazionale a una data")
                        }

                        Section {
                            HStack(spacing: 0) {
                                WheelColumn(title: "Settimane", selection: $store.targetWeeks, range: 0...45)
                                WheelColumn(title: "Giorni", selection: $store.targetDays, range: 0...6)
                            }
                            .listRowInsets(EdgeInsets(top: 0, leading: 8, bottom: 0, trailing: 8))
                            if let date = store.dateFromTargetAge {
                                LabeledContent("Data") {
                                    Text(date, format: .dateTime.day().month(.wide).year())
                                        .font(.headline)
                                        .contentTransition(.numericText())
                                }
                            }
                        } header: {
                            Text("Data da epoca gestazionale")
                        }
                    }
                    .animation(.default, value: store.targetDate)
                    .animation(.default, value: store.targetWeeks)
                    .animation(.default, value: store.targetDays)
                } else {
                    ContentUnavailableView {
                        Label("Nessuna gravidanza", systemImage: "calendar.badge.exclamationmark")
                    } description: {
                        Text("Inserisci la data dell'ultima mestruazione o la data presunta del parto per usare i calcoli.")
                    } actions: {
                        Button("Inserisci data", action: onSetReference)
                            .buttonStyle(.glassProminent)
                    }
                }
            }
            .adBanner()
            .navigationTitle("Calcoli")
        }
    }
}

/// Colonna a rotella con l'etichetta accanto al valore, come il selettore del Timer di iOS.
private struct WheelColumn: View {
    let title: LocalizedStringKey
    @Binding var selection: Int
    let range: ClosedRange<Int>

    var body: some View {
        HStack(spacing: 4) {
            Picker(title, selection: $selection) {
                ForEach(range, id: \.self) { value in
                    Text(value, format: .number)
                        .monospacedDigit()
                        .tag(value)
                }
            }
            .pickerStyle(.wheel)
            .labelsHidden()
            .frame(width: 64, height: 150)
            .clipped()

            Text(title)
                .font(.body.weight(.semibold))
                .fixedSize()
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    ToolsView {}
        .environment(PregnancyStore(defaults: UserDefaults(suiteName: "preview")!))
        .environment(AdsManager())
}
