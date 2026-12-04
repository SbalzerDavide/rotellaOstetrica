import SwiftUI

/// Partial-height sheet: the system renders it with Liquid Glass, so it keeps
/// the default presentation background.
struct DatePickerSheet: View {
    let title: LocalizedStringResource
    let onConfirm: (Date) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var date: Date

    init(title: LocalizedStringResource, initialDate: Date, onConfirm: @escaping (Date) -> Void) {
        self.title = title
        self.onConfirm = onConfirm
        _date = State(initialValue: initialDate)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                DatePicker(String(localized: title), selection: $date, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                    .padding(.horizontal)
            }
            .navigationTitle(Text(title))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(role: .close) { dismiss() }
                }
                ToolbarItem(placement: .bottomBar) {
                    Button("Oggi") { date = .now }
                        .disabled(Calendar.current.isDateInToday(date))
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(role: .confirm) {
                        onConfirm(date)
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
