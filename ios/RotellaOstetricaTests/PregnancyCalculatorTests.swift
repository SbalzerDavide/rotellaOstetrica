import Foundation
import Testing
@testable import RotellaOstetrica

@MainActor
struct PregnancyCalculatorTests {
    private let calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "Europe/Rome")!
        return calendar
    }()

    private func date(_ year: Int, _ month: Int, _ day: Int, hour: Int = 0) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
    }

    @Test func deliveryDateIs280DaysAfterLMP() {
        let edd = PregnancyCalculator.deliveryDate(fromLastMenstrualPeriod: date(2026, 1, 1), calendar: calendar)
        #expect(edd == date(2026, 10, 8))
    }

    @Test func lmpFromDeliveryDateRoundTrips() {
        let lmp = date(2026, 3, 15)
        let edd = PregnancyCalculator.deliveryDate(fromLastMenstrualPeriod: lmp, calendar: calendar)
        #expect(PregnancyCalculator.lastMenstrualPeriod(fromDeliveryDate: edd, calendar: calendar) == lmp)
    }

    @Test func gestationalAgeIgnoresTimeOfDayAndDaylightSaving() {
        // 29 March 2026 is the DST switch in Europe/Rome: a millisecond-based
        // difference would lose a day here.
        let age = PregnancyCalculator.gestationalAge(
            lastMenstrualPeriod: date(2026, 3, 1, hour: 23),
            on: date(2026, 4, 1, hour: 1),
            calendar: calendar
        )
        #expect(age.totalDays == 31)
        #expect(age.weeks == 4)
        #expect(age.days == 3)
        #expect(age.compact == "4+3")
    }

    @Test func gestationalAgeAtTermIs40Weeks() {
        let lmp = date(2026, 1, 1)
        let edd = PregnancyCalculator.deliveryDate(fromLastMenstrualPeriod: lmp, calendar: calendar)
        let age = PregnancyCalculator.gestationalAge(lastMenstrualPeriod: lmp, on: edd, calendar: calendar)
        #expect(age.weeks == 40 && age.days == 0)
        #expect(age.trimester == .third)
    }

    @Test func dateBeforeLMPIsNotStarted() {
        let age = PregnancyCalculator.gestationalAge(
            lastMenstrualPeriod: date(2026, 5, 10),
            on: date(2026, 5, 1),
            calendar: calendar
        )
        #expect(age.isBeforeConception)
        #expect(age.trimester == .notStarted)
    }

    @Test(arguments: [(13, 6, Trimester.first), (14, 0, .second), (27, 6, .second), (28, 0, .third), (42, 0, .postTerm)])
    func trimesterBoundaries(weeks: Int, days: Int, expected: Trimester) {
        #expect(GestationalAge(totalDays: weeks * 7 + days).trimester == expected)
    }

    @Test func dateFromGestationalAge() {
        let result = PregnancyCalculator.date(lastMenstrualPeriod: date(2026, 1, 1), weeks: 12, days: 3, calendar: calendar)
        #expect(result == date(2026, 3, 29))
    }

    @Test func storeConvertsDeliveryDateAndPersists() {
        let suite = "tests-\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suite)!
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = PregnancyStore(defaults: defaults)
        store.referenceKind = .expectedDelivery
        let edd = Calendar.gregorianCurrent.startOfDay(for: .now)
        store.setReferenceDate(edd)

        #expect(store.deliveryDate == edd)
        #expect(store.gestationalAge()?.weeks == 40)

        let reloaded = PregnancyStore(defaults: defaults)
        #expect(reloaded.referenceKind == .expectedDelivery)
        #expect(reloaded.lastMenstrualPeriod == store.lastMenstrualPeriod)

        reloaded.reset()
        #expect(!PregnancyStore(defaults: defaults).hasPregnancy)
    }
}
