import Foundation
import Observation

/// Which date the user enters to date the pregnancy.
enum ReferenceKind: String, CaseIterable, Identifiable {
    case lastMenstrualPeriod
    case expectedDelivery

    var id: Self { self }

    var title: LocalizedStringResource {
        switch self {
        case .lastMenstrualPeriod: "Ultima mestruazione"
        case .expectedDelivery: "Data presunta del parto"
        }
    }

    var shortTitle: LocalizedStringResource {
        switch self {
        case .lastMenstrualPeriod: "UM"
        case .expectedDelivery: "DPP"
        }
    }
}

@Observable
final class PregnancyStore {
    private enum Key {
        static let kind = "referenceKind"
        static let lmp = "lastMenstrualPeriod"
    }

    @ObservationIgnored private let defaults: UserDefaults

    var referenceKind: ReferenceKind {
        didSet { defaults.set(referenceKind.rawValue, forKey: Key.kind) }
    }

    /// The pregnancy is stored as its last menstrual period; every other date derives from it.
    private(set) var lastMenstrualPeriod: Date? {
        didSet {
            if let lastMenstrualPeriod {
                defaults.set(lastMenstrualPeriod, forKey: Key.lmp)
            } else {
                defaults.removeObject(forKey: Key.lmp)
            }
        }
    }

    // Inputs of the "Calcoli" tab.
    var targetDate: Date = .now
    var targetWeeks = 0
    var targetDays = 0

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        referenceKind = defaults.string(forKey: Key.kind).flatMap(ReferenceKind.init) ?? .lastMenstrualPeriod
        lastMenstrualPeriod = defaults.object(forKey: Key.lmp) as? Date
        #if DEBUG
        // Screenshot automation: values passed as launch arguments.
        if let date = defaults.object(forKey: "screenshotTargetDate") as? Date { targetDate = date }
        targetWeeks = defaults.integer(forKey: "screenshotTargetWeeks")
        targetDays = defaults.integer(forKey: "screenshotTargetDays")
        #endif
    }

    var hasPregnancy: Bool { lastMenstrualPeriod != nil }

    var deliveryDate: Date? {
        lastMenstrualPeriod.map { PregnancyCalculator.deliveryDate(fromLastMenstrualPeriod: $0) }
    }

    /// The date shown in the input row, according to the selected reference kind.
    var referenceDate: Date? {
        switch referenceKind {
        case .lastMenstrualPeriod: lastMenstrualPeriod
        case .expectedDelivery: deliveryDate
        }
    }

    func setReferenceDate(_ date: Date) {
        switch referenceKind {
        case .lastMenstrualPeriod:
            lastMenstrualPeriod = Calendar.gregorianCurrent.startOfDay(for: date)
        case .expectedDelivery:
            lastMenstrualPeriod = PregnancyCalculator.lastMenstrualPeriod(fromDeliveryDate: date)
        }
    }

    func gestationalAge(on date: Date = .now) -> GestationalAge? {
        lastMenstrualPeriod.map { PregnancyCalculator.gestationalAge(lastMenstrualPeriod: $0, on: date) }
    }

    var dateFromTargetAge: Date? {
        lastMenstrualPeriod.map {
            PregnancyCalculator.date(lastMenstrualPeriod: $0, weeks: targetWeeks, days: targetDays)
        }
    }

    func reset() {
        lastMenstrualPeriod = nil
        targetDate = .now
        targetWeeks = 0
        targetDays = 0
    }
}
