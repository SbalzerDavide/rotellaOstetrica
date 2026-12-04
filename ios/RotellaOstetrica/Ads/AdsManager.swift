import GoogleMobileAds
import SwiftUI
import UserMessagingPlatform

/// Consenso (Google UMP, per UE/SEE e Regno Unito) e avvio di AdMob.
/// Gli annunci sono sempre non personalizzati: niente richiesta di tracciamento (ATT).
@Observable
final class AdsManager {
    /// Il consenso permette di chiedere annunci e l'SDK è avviato.
    private(set) var canShowAds = false
    /// L'utente deve poter riaprire il modulo di consenso (obbligatorio nell'UE).
    private(set) var privacyOptionsRequired = false

    let bannerUnitID: String?
    private var started = false

    init(bundle: Bundle = .main) {
        let unitID = bundle.object(forInfoDictionaryKey: "GADBannerAdUnitID") as? String
        bannerUnitID = (unitID?.isEmpty == false) ? unitID : nil
    }

    /// Annunci disattivati nei test e, in Debug, con `-hideAds YES` (screenshot per l'App Store).
    private var isDisabled: Bool {
        if ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil { return true }
        #if DEBUG
        if UserDefaults.standard.bool(forKey: "hideAds") { return true }
        #endif
        return bannerUnitID == nil
    }

    func start() async {
        guard !started, !isDisabled else { return }
        started = true

        let consent = ConsentInformation.shared
        let parameters = RequestParameters()
        #if DEBUG
        // -debugConsentGeography EEA|other simula la posizione dell'utente per il modulo di consenso.
        if let geography = UserDefaults.standard.string(forKey: "debugConsentGeography") {
            let debug = DebugSettings()
            debug.geography = geography == "EEA" ? .EEA : .other
            parameters.debugSettings = debug
            ConsentInformation.shared.reset()
        }
        #endif

        do {
            try await consent.requestConsentInfoUpdate(with: parameters)
            try await ConsentForm.loadAndPresentIfRequired(from: nil)
        } catch {
            // Senza rete o con un errore del modulo si usa il consenso già salvato, se c'è.
        }
        privacyOptionsRequired = consent.privacyOptionsRequirementStatus == .required

        if consent.canRequestAds {
            await MobileAds.shared.start()
            canShowAds = true
        }
    }

    func presentPrivacyOptions() async {
        try? await ConsentForm.presentPrivacyOptionsForm(from: nil)
        canShowAds = ConsentInformation.shared.canRequestAds
        if canShowAds { await MobileAds.shared.start() }
    }
}
