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
                            Stepper(value: $store.targetWeeks, in: 0...45) {
                                LabeledContent("Settimane") {
                                    Text(store.targetWeeks, format: .number).monospacedDigit()
                                }
                            }
                            Stepper(value: $store.targetDays, in: 0...6) {
                                LabeledContent("Giorni") {
                                    Text(store.targetDays, format: .number).monospacedDigit()
                                }
                            }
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
            .navigationTitle("Calcoli")
        }
    }
}

#Preview {
    ToolsView {}
        .environment(PregnancyStore(defaults: UserDefaults(suiteName: "preview")!))
        .environment(AdsManager())
}
