import SwiftUI

/// Metodo di calcolo e fonti mediche (Apple, Guideline 1.4.1: i calcoli medici devono citare le fonti).
struct SourcesView: View {
    var body: some View {
        List {
            Section {
                Text("La data presunta del parto è il primo giorno dell'ultima mestruazione più 280 giorni (40 settimane), secondo la regola di Naegele.")
                Text("L'epoca gestazionale è il tempo trascorso dal primo giorno dell'ultima mestruazione, espresso in settimane compiute più giorni (per esempio 12+3).")
                Text("Trimestri: il primo va fino a 13+6, il secondo da 14+0 a 27+6, il terzo da 28+0. Da 42+0 la gravidanza è oltre il termine.")
            } header: {
                Text("Metodo di calcolo")
            }

            Section {
                SourceLink(
                    title: "ACOG Committee Opinion n. 700: Methods for Estimating the Due Date (2017)",
                    url: "https://www.acog.org/clinical/clinical-guidance/committee-opinion/articles/2017/05/methods-for-estimating-the-due-date"
                )
                SourceLink(
                    title: "ACOG: How Your Fetus Grows During Pregnancy",
                    url: "https://www.acog.org/womens-health/faqs/how-your-fetus-grows-during-pregnancy"
                )
                SourceLink(
                    title: "ACOG Committee Opinion n. 579: Definition of Term Pregnancy (2013)",
                    url: "https://www.acog.org/clinical/clinical-guidance/committee-opinion/articles/2013/11/definition-of-term-pregnancy"
                )
                SourceLink(
                    title: "MedlinePlus: Gestational age",
                    url: "https://medlineplus.gov/ency/article/002367.htm"
                )
            } header: {
                Text("Fonti")
            } footer: {
                Text("Le date sono stime. Un'ecografia, soprattutto nel primo trimestre, può correggere la data presunta del parto. L'app non sostituisce il parere del medico o dell'ostetrica.")
            }
        }
        .navigationTitle("Fonti e metodo")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct SourceLink: View {
    /// Titoli delle pubblicazioni: restano in inglese, come nell'originale.
    let title: String
    let url: String

    var body: some View {
        if let destination = URL(string: url) {
            Link(destination: destination) {
                HStack {
                    Text(verbatim: title)
                        .foregroundStyle(.primary)
                    Spacer()
                    Image(systemName: "arrow.up.right.square")
                        .foregroundStyle(.tint)
                        .accessibilityHidden(true)
                }
            }
        }
    }
}

/// Riga che apre le fonti, da mettere in fondo alle schermate con i calcoli.
struct SourcesSection: View {
    var body: some View {
        Section {
            NavigationLink {
                SourcesView()
            } label: {
                Label("Fonti e metodo di calcolo", systemImage: "book.closed")
            }
        }
    }
}

#Preview {
    NavigationStack { SourcesView() }
}
