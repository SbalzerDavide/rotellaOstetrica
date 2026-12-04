import Combine
import SwiftUI

struct PregnancyView: View {
    @Environment(PregnancyStore.self) private var store
    @Environment(AdsManager.self) private var ads
    @State private var isPickingDate = {
        #if DEBUG
        // Screenshot automation: -screenshotShowDatePicker YES
        UserDefaults.standard.bool(forKey: "screenshotShowDatePicker")
        #else
        false
        #endif
    }()
    @State private var isConfirmingReset = false
    @State private var today = Date.now
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        @Bindable var store = store

        NavigationStack {
            List {
                Section {
                    Picker("Tipo di data", selection: $store.referenceKind) {
                        ForEach(ReferenceKind.allCases) { kind in
                            Text(kind.title).tag(kind)
                        }
                    }
                    .pickerStyle(.segmented)

                    Button {
                        isPickingDate = true
                    } label: {
                        LabeledContent {
                            if let date = store.referenceDate {
                                Text(date, format: .dateTime.day().month(.wide).year())
                            } else {
                                Text("Seleziona")
                                    .foregroundStyle(.tint)
                            }
                        } label: {
                            Label {
                                Text(store.referenceKind.title)
                            } icon: {
                                Image(systemName: "calendar")
                            }
                        }
                    }
                    .tint(.primary)
                } header: {
                    Text("Data di riferimento")
                } footer: {
                    Text("Inserisci il primo giorno dell'ultima mestruazione oppure la data presunta del parto.")
                }

                if let lmp = store.lastMenstrualPeriod, let edd = store.deliveryDate {
                    SummarySection(lastMenstrualPeriod: lmp, deliveryDate: edd, today: today)
                }

                if ads.privacyOptionsRequired {
                    Section {
                        Button("Preferenze sulla privacy") {
                            Task { await ads.presentPrivacyOptions() }
                        }
                    } footer: {
                        Text("Gestisci il consenso per la pubblicità.")
                    }
                }
            }
            .navigationTitle("Rotella Ostetrica")
            // Keep "today" correct while the app stays open across midnight.
            .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in
                today = .now
            }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { today = .now }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Azzera", systemImage: "arrow.counterclockwise") {
                        isConfirmingReset = true
                    }
                    .disabled(!store.hasPregnancy)
                    .confirmationDialog(
                        "Azzerare i dati della gravidanza?",
                        isPresented: $isConfirmingReset,
                        titleVisibility: .visible
                    ) {
                        Button("Azzera", role: .destructive) {
                            withAnimation { store.reset() }
                        }
                    }
                }
            }
            .sheet(isPresented: $isPickingDate) {
                DatePickerSheet(
                    title: store.referenceKind.title,
                    initialDate: store.referenceDate ?? .now
                ) { date in
                    withAnimation { store.setReferenceDate(date) }
                }
            }
        }
    }
}

private struct SummarySection: View {
    let lastMenstrualPeriod: Date
    let deliveryDate: Date
    let today: Date

    var body: some View {
        let age = PregnancyCalculator.gestationalAge(lastMenstrualPeriod: lastMenstrualPeriod, on: today)
        let daysToTerm = PregnancyCalculator.daysUntil(deliveryDate, from: today)

        Section {
            GestationalAgeHeader(age: age)

            LabeledContent("Ultima mestruazione") {
                Text(lastMenstrualPeriod, format: .dateTime.day().month(.abbreviated).year())
            }
            LabeledContent("Data presunta del parto") {
                Text(deliveryDate, format: .dateTime.day().month(.abbreviated).year())
            }
            LabeledContent(daysToTerm >= 0 ? "Giorni al termine" : "Giorni oltre il termine") {
                Text(abs(daysToTerm), format: .number)
                    .monospacedDigit()
                    .contentTransition(.numericText())
            }
            LabeledContent("Settimane") {
                Text(max(age.weeks, 0), format: .number).monospacedDigit()
            }
            LabeledContent("Giorni") {
                Text(max(age.days, 0), format: .number).monospacedDigit()
            }
        } header: {
            Text("Riepilogo della gravidanza")
        }
    }
}

private struct GestationalAgeHeader: View {
    let age: GestationalAge

    private var progress: Double {
        min(max(Double(age.totalDays) / Double(PregnancyCalculator.durationInDays), 0), 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("Epoca gestazionale oggi")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Spacer()
                Text(age.trimester.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.tint)
            }

            if age.isBeforeConception {
                Text("La gravidanza non è ancora iniziata")
                    .font(.title3.weight(.semibold))
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(age.compact)
                        .font(.system(.largeTitle, design: .rounded, weight: .bold))
                        .monospacedDigit()
                        .contentTransition(.numericText())
                    Text("settimane + giorni")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text("\(age.weeks) settimane e \(age.days) giorni"))
            }

            ProgressView(value: progress) {
                EmptyView()
            } currentValueLabel: {
                HStack {
                    Text("0")
                    Spacer()
                    Text("40 sett.")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 6)
    }
}

#Preview {
    let store = PregnancyStore(defaults: UserDefaults(suiteName: "preview")!)
    store.setReferenceDate(Calendar.current.date(byAdding: .day, value: -88, to: .now)!)
    return PregnancyView().environment(store).environment(AdsManager())
}
