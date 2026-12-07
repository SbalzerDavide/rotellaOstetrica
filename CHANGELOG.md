# Changelog

Modifiche rilevanti del progetto. Le voci segnate con **⚠️ IMPORTANTE** cambiano il comportamento dell'app verso l'utente, i dati dichiarati ad Apple o la privacy, e vanno lette prima di ogni rilascio.

## [iOS 1.0 (7)] - 2026-12-07

### Corretto
- **⚠️ IMPORTANTE**: la richiesta di tracciamento di iOS (ATT) ora compare anche subito dopo il modulo GDPR di Google. Nella build 6 iOS la ignorava senza mostrarla, perché l'app la chiedeva mentre il modulo si stava ancora chiudendo. Ora l'app aspetta un secondo, controlla di essere in primo piano e riprova fino a 3 volte (`ios/RotellaOstetrica/Ads/AdsManager.swift`).

## [iOS 1.0 (6)] - 2026-12-07

Risposta al rifiuto di App Review del 7 dicembre 2026 (Guideline 5.1.2(i)): il modulo GDPR diceva che l'app traccia, ma l'app non chiedeva il permesso ATT.

### Aggiunto
- **⚠️ IMPORTANTE**: richiesta di tracciamento di iOS (App Tracking Transparency) al primo avvio, prima di avviare AdMob e di chiedere annunci. In UE/SEE/Regno Unito compare dopo il modulo GDPR, negli altri paesi è la prima cosa mostrata.
- Testo della richiesta (`NSUserTrackingUsageDescription`) tradotto in italiano, inglese, spagnolo, francese, tedesco e portoghese.

### Modificato
- **⚠️ IMPORTANTE**: gli annunci sono personalizzati se l'utente tocca "Consenti" nella richiesta di tracciamento; altrimenti restano non personalizzati (`npa=1`). Prima erano sempre non personalizzati.
- **⚠️ IMPORTANTE**: il manifesto privacy (`PrivacyInfo.xcprivacy`) ora dichiara `NSPrivacyTracking = true`.
- **⚠️ IMPORTANTE**: App Store Connect → Privacy dell'app: posizione approssimativa, ID dispositivo, interazione con il prodotto e dati pubblicitari ora sono dichiarati come "usati per il tracciamento".
- **⚠️ IMPORTANTE**: l'informativa privacy (`docs/privacy.html`, italiano e inglese) spiega la richiesta di tracciamento e come cambiare scelta in Impostazioni → Privacy e sicurezza → Tracciamento.
- Descrizione dello store (`ios/AppStore/metadata.md` e App Store Connect, italiano e inglese): tolti "nessun tracciamento" e "non personalizzato".
- Note per la revisione (`ios/AppStore/review.md`): spiegano dove compare la richiesta di tracciamento.
