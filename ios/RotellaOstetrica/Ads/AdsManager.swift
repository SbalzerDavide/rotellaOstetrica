import AppTrackingTransparency
import GoogleMobileAds
import SwiftUI
import UserMessagingPlatform

/// Consenso (Google UMP, per UE/SEE e Regno Unito), permesso di tracciamento (ATT) e avvio di AdMob.
/// Gli annunci sono personalizzati solo se l'utente consente il tracciamento; altrimenti non personalizzati.
@Observable
final class AdsManager {
    /// Il consenso permette di chiedere annunci e l'SDK è avviato.
    private(set) var canShowAds = false
    /// L'utente ha consentito il tracciamento (ATT): si possono chiedere annunci personalizzati.
    private(set) var trackingAuthorized = false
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

        // Prima il modulo GDPR (solo UE/SEE e Regno Unito), poi la richiesta ATT: Apple (5.1.1(iv))
        // non vuole che il modulo chieda di nuovo il tracciamento a chi l'ha appena negato con ATT.
        do {
            try await consent.requestConsentInfoUpdate(with: parameters)
            try await ConsentForm.loadAndPresentIfRequired(from: nil)
        } catch {
            // Senza rete o con un errore del modulo si usa il consenso già salvato, se c'è.
        }
        privacyOptionsRequired = consent.privacyOptionsRequirementStatus == .required

        // Nessun annuncio (quindi nessun dato raccolto) prima della risposta ATT.
        trackingAuthorized = await requestTrackingAuthorization() == .authorized

        if consent.canRequestAds {
            await MobileAds.shared.start()
            canShowAds = true
        }
    }

    /// Mostra la richiesta di sistema una sola volta; le volte successive restituisce la scelta salvata.
    /// iOS ignora la richiesta (restituendo `.notDetermined` senza mostrarla) se l'app non è attiva
    /// o se un'altra schermata si sta ancora chiudendo: si aspetta e si riprova.
    @MainActor
    private func requestTrackingAuthorization() async -> ATTrackingManager.AuthorizationStatus {
        for _ in 0..<5 {
            guard ATTrackingManager.trackingAuthorizationStatus == .notDetermined else { break }
            try? await Task.sleep(for: .seconds(1))
            await waitUntilActive()
            let status = await ATTrackingManager.requestTrackingAuthorization()
            if status != .notDetermined { return status }
        }
        return ATTrackingManager.trackingAuthorizationStatus
    }

    @MainActor
    private func waitUntilActive() async {
        // La sequenza si registra subito, così non si perde una notifica arrivata durante il controllo.
        let becameActive = NotificationCenter.default.notifications(named: UIApplication.didBecomeActiveNotification)
        guard UIApplication.shared.applicationState != .active else { return }
        for await _ in becameActive { return }
    }

    func presentPrivacyOptions() async {
        try? await ConsentForm.presentPrivacyOptionsForm(from: nil)
        canShowAds = ConsentInformation.shared.canRequestAds
        if canShowAds {
            trackingAuthorized = await requestTrackingAuthorization() == .authorized
            await MobileAds.shared.start()
        }
    }
}
