# Rotella Ostetrica — iOS

Versione nativa SwiftUI della calcolatrice ostetrica, per iOS 26+ con design Liquid Glass.

## Requisiti
- Xcode 26 o successivo
- iOS 26.0+

## Avvio
Apri `RotellaOstetrica.xcodeproj` e lancia lo scheme **RotellaOstetrica**.

Da terminale:

```bash
xcodebuild -project RotellaOstetrica.xcodeproj -scheme RotellaOstetrica \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' test
```

## Struttura
- `Model/PregnancyCalculator.swift` — regola di Naegele (UM + 280 giorni), epoca gestazionale, trimestri. Lavora a giorni di calendario, così il cambio d'ora non sposta i risultati.
- `Model/PregnancyStore.swift` — stato osservabile, salvato in `UserDefaults`.
- `Views/` — `TabView` (Gravidanza, Calcoli), sheet per la scelta della data.
- `Ads/` — pubblicità Google AdMob: `AdsManager` (consenso GDPR con Google UMP, avvio dell'SDK) e `BannerAd` (banner adattivo ancorato in basso, solo annunci non personalizzati, `npa=1`). Nessuna richiesta di tracciamento (ATT).
- `Config/Info.plist` — unito all'Info.plist generato: ID AdMob (dalle impostazioni di build `GAD_APP_ID` e `GAD_BANNER_UNIT_ID`) e identificativi SKAdNetwork di Google.
- `Localizable.xcstrings` — italiano (lingua sorgente), inglese, spagnolo, francese, tedesco e portoghese (Brasile).

## Liquid Glass
Il vetro è usato solo nel livello di navigazione e controllo, mai sul contenuto:
- tab bar, barre di navigazione, toolbar e sheet sono componenti di sistema, senza sfondi personalizzati, quindi ricevono il vetro in automatico;
- la tab bar si riduce durante lo scroll (`tabBarMinimizeBehavior`);
- nello sheet della data i pulsanti usano i ruoli di sistema `.close` e `.confirm`; lo sheet ha altezza parziale e lo sfondo predefinito;
- l'unica azione principale personalizzata usa `.buttonStyle(.glassProminent)`;
- Riduci trasparenza, Aumenta contrasto, Dynamic Type e modalità scura funzionano grazie ai componenti e ai colori di sistema.

## Pubblicità (AdMob)
- In Debug si usano gli ID di prova di Google: gli annunci mostrano "Test mode".
- In Release si usano gli ID reali dell'app AdMob "Rotella Ostetrica" (`GAD_APP_ID`, `GAD_BANNER_UNIT_ID` nella configurazione Release del target).
- Argomenti di avvio utili in Debug: `-hideAds YES` (nessun banner, usato per gli screenshot), `-debugConsentGeography EEA` o `other` (simula un utente dentro o fuori dall'UE per il modulo di consenso).
