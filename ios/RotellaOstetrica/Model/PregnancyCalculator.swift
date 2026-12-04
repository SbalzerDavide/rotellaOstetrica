import Foundation

/// Gestational age expressed as completed weeks plus days (e.g. 12+3).
nonisolated struct GestationalAge: Equatable, Sendable {
    let totalDays: Int

    var weeks: Int { totalDays / 7 }
    var days: Int { totalDays % 7 }
    var isBeforeConception: Bool { totalDays < 0 }

    /// Standard obstetric notation, e.g. "12+3".
    var compact: String { "\(weeks)+\(days)" }

    var trimester: Trimester {
        switch totalDays {
        case ..<0: .notStarted
        case ..<(14 * 7): .first
        case ..<(28 * 7): .second
        case ..<(42 * 7): .third
        default: .postTerm
        }
    }
}

nonisolated enum Trimester: Sendable {
    case notStarted, first, second, third, postTerm

    var title: LocalizedStringResource {
        switch self {
        case .notStarted: "Non iniziata"
        case .first: "1° trimestre"
        case .second: "2° trimestre"
        case .third: "3° trimestre"
        case .postTerm: "Oltre il termine"
        }
    }
}

/// Naegele's rule: the estimated due date is 280 days (40 weeks) after the
/// first day of the last menstrual period. All arithmetic works on calendar
/// days, so daylight-saving changes never shift a result by one day.
nonisolated enum PregnancyCalculator {
    static let durationInDays = 280

    static func deliveryDate(fromLastMenstrualPeriod lmp: Date, calendar: Calendar = .gregorianCurrent) -> Date {
        addingDays(durationInDays, to: lmp, calendar: calendar)
    }

    static func lastMenstrualPeriod(fromDeliveryDate edd: Date, calendar: Calendar = .gregorianCurrent) -> Date {
        addingDays(-durationInDays, to: edd, calendar: calendar)
    }

    static func gestationalAge(lastMenstrualPeriod lmp: Date, on date: Date, calendar: Calendar = .gregorianCurrent) -> GestationalAge {
        let days = calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: lmp),
            to: calendar.startOfDay(for: date)
        ).day ?? 0
        return GestationalAge(totalDays: days)
    }

    static func date(lastMenstrualPeriod lmp: Date, weeks: Int, days: Int, calendar: Calendar = .gregorianCurrent) -> Date {
        addingDays(weeks * 7 + days, to: lmp, calendar: calendar)
    }

    static func daysUntil(_ date: Date, from reference: Date, calendar: Calendar = .gregorianCurrent) -> Int {
        calendar.dateComponents(
            [.day],
            from: calendar.startOfDay(for: reference),
            to: calendar.startOfDay(for: date)
        ).day ?? 0
    }

    private static func addingDays(_ days: Int, to date: Date, calendar: Calendar) -> Date {
        let start = calendar.startOfDay(for: date)
        return calendar.date(byAdding: .day, value: days, to: start) ?? start
    }
}

extension Calendar {
    /// Gregorian calendar in the user's time zone: obstetric dating is always Gregorian.
    nonisolated static var gregorianCurrent: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        calendar.locale = .current
        return calendar
    }
}
