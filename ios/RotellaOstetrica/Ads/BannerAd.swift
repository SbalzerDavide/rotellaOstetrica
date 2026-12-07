import GoogleMobileAds
import SwiftUI

extension View {
    /// Banner adattivo ancorato in fondo al contenuto, sopra la tab bar.
    /// Occupa spazio solo quando un annuncio è stato caricato.
    func adBanner() -> some View {
        modifier(AdBannerModifier())
    }
}

private struct AdBannerModifier: ViewModifier {
    @Environment(AdsManager.self) private var ads

    func body(content: Content) -> some View {
        content.safeAreaInset(edge: .bottom, spacing: 0) {
            if ads.canShowAds, let unitID = ads.bannerUnitID {
                AnchoredBanner(unitID: unitID, personalized: ads.trackingAuthorized)
            }
        }
    }
}

private struct AnchoredBanner: View {
    let unitID: String
    let personalized: Bool
    @State private var isLoaded = false
    @State private var width: CGFloat = 0

    var body: some View {
        let size = largeAnchoredAdaptiveBanner(width: width).size
        ZStack {
            if width > 0 {
                BannerViewContainer(unitID: unitID, personalized: personalized, adSize: largeAnchoredAdaptiveBanner(width: width), isLoaded: $isLoaded)
                    .frame(width: size.width, height: size.height)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: isLoaded ? size.height : 0)
        .clipped()
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .accessibilityElement(children: .contain)
        .accessibilityLabel(Text("Pubblicità"))
    }
}

private struct BannerViewContainer: UIViewRepresentable {
    let unitID: String
    let personalized: Bool
    let adSize: AdSize
    @Binding var isLoaded: Bool

    func makeCoordinator() -> Coordinator { Coordinator(isLoaded: $isLoaded) }

    func makeUIView(context: Context) -> BannerView {
        let banner = BannerView(adSize: adSize)
        banner.adUnitID = unitID
        banner.delegate = context.coordinator
        banner.load(Self.request(personalized: personalized))
        return banner
    }

    func updateUIView(_ banner: BannerView, context: Context) {
        // Nuova larghezza (rotazione, iPad multitasking): ricarica con la misura giusta.
        guard !isAdSizeEqualToSize(size1: banner.adSize, size2: adSize) else { return }
        banner.adSize = adSize
        banner.load(Self.request(personalized: personalized))
    }

    /// Annunci non personalizzati se l'utente non ha consentito il tracciamento.
    /// Nell'UE/SEE la personalizzazione dipende anche dal consenso GDPR, che l'SDK legge da solo.
    private static func request(personalized: Bool) -> Request {
        let request = Request()
        guard !personalized else { return request }
        let extras = Extras()
        extras.additionalParameters = ["npa": "1"]
        request.register(extras)
        return request
    }

    final class Coordinator: NSObject, BannerViewDelegate {
        @Binding var isLoaded: Bool
        init(isLoaded: Binding<Bool>) { _isLoaded = isLoaded }

        func bannerViewDidReceiveAd(_ bannerView: BannerView) { isLoaded = true }
        func bannerView(_ bannerView: BannerView, didFailToReceiveAdWithError error: Error) { isLoaded = false }
    }
}
