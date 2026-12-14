# Pubblicazione su App Store — checklist

Stato al 4 dicembre 2026. ✅ fatto · 👤 da fare a mano (serve il tuo account o una tua decisione)

## 1. App e build
- ✅ Bundle ID `com.davidesbalzer.rotellaostetrica`, team `HQ4767F378`
- ✅ Scheda dell'app creata su App Store Connect
- ✅ Manifesto privacy (`PrivacyInfo.xcprivacy`) e dichiarazione sulla crittografia nella build
- ✅ Avviso "strumento informativo" nell'app (linea guida 1.4.1 per le app mediche)
- ✅ Build **1.0 (2)** caricata, senza pubblicità
- ✅ Build **1.0 (3)** con pubblicità caricata il 5 dicembre 2026
- ✅ Build **1.0 (4)** caricata il 5 dicembre 2026: riepilogo semplificato, rotelle settimane/giorni in Calcoli, banner che non copre più le preferenze privacy
- ✅ Build **1.0 (5)** caricata il 5 dicembre 2026: in Calcoli anche epoca gestazionale di oggi e data presunta del parto
- ✅ Build **1.0 (6)** caricata il 7 dicembre 2026: richiesta di tracciamento (ATT) dopo il modulo GDPR
- ✅ Build **1.0 (7)** caricata il 7 dicembre 2026: la richiesta ATT ora compare anche subito dopo il modulo GDPR (nella 6 iOS la ignorava)
- ✅ Build **1.0 (8)** caricata il 10 dicembre 2026: la richiesta ATT compare all'apertura, prima del modulo GDPR (nella 7 iOS la scartava ancora); respinta come binario non valido (ITMS-91064, `NSPrivacyTracking = true` senza domini)
- ✅ Build **1.0 (9)** caricata il 10 dicembre 2026: come la 8, con `NSPrivacyTracking = false`; ATT superata, respinta l'11 dicembre per la Guideline 1.4.1 (mancano le fonti dei calcoli medici)
- ✅ Build **1.0 (10)** caricata il 12 dicembre 2026: schermata "Fonti e metodo di calcolo" (ACOG, MedlinePlus) in fondo a Gravidanza e Calcoli (respinta il 14 dicembre 2026 per la Guideline 5.1.1(iv): il modulo GDPR chiedeva il tracciamento dopo il "No" ad ATT)
- ✅ Build **1.0 (11)** caricata il 14 dicembre 2026: prima il modulo GDPR, poi la richiesta ATT

## 2. Privacy policy e pagina di supporto
- ✅ Pagine pronte in `docs/` (`index.html` supporto, `privacy.html` privacy), in italiano e inglese
- 👤 Fai push e attiva GitHub Pages: repo → Settings → Pages → Branch `main`, cartella `/docs`
  - URL risultanti: `https://sbalzerdavide.github.io/rotellaOstetrica/` e `.../privacy.html`
  - Con un repo privato, GitHub Pages richiede un piano a pagamento: in alternativa pubblica le due pagine altrove e aggiorna gli URL in `metadata.md`

## 3. Scheda dello store (App Store Connect → la tua app)
- ✅ Testi IT/EN pronti in [`metadata.md`](metadata.md): sottotitolo, descrizione, parole chiave, testo promozionale
- ✅ Screenshot pronti in `screenshots/` (iPhone 6,9" e iPad 13", IT ed EN, 4 per dispositivo)
- 👤 Copia testi e screenshot in App Store Connect; aggiungi l'inglese come seconda lingua
- 👤 Informazioni sull'app: categoria Medicina (secondaria Salute e fitness), URL privacy
- 👤 Prezzi e disponibilità: Gratis, paesi in cui distribuire

## 4. Questionari — risposte in [`review.md`](review.md)
- 👤 Privacy dell'app → "Nessun dato raccolto"
- 👤 Classificazione per età → tutto "No" (risultato 4+)
- 👤 Dispositivo medico regolamentato → No
- 👤 Stato di commerciante DSA (Business → Conformità DSA): obbligatorio per l'UE, decisione tua
- 👤 Informazioni per la revisione: contatto e note (testo pronto in `review.md`)

## 4b. Pubblicità (AdMob)
- ✅ SDK Google Mobile Ads 13.13 con consenso GDPR (UMP), banner in basso
- ✅ Richiesta ATT dopo il modulo GDPR (Apple ha rifiutato la 1.0 (3) il 7 dicembre 2026, Guideline 5.1.2(i)): annunci personalizzati solo con "Consenti", altrimenti `npa=1`; `NSPrivacyTracking = false` nel manifesto (vedi `review.md`)
- 👤 App Store Connect → **Privacy dell'app**: segna i dati usati per il tracciamento come in `review.md`, aggiorna descrizione (`metadata.md`) e **Note per la revisione** (testo nuovo in `review.md`), poi invia la build **1.0 (11)** (inviata il 14 dicembre 2026 al posto della 10, con il nuovo paragrafo sul consenso nelle note)
- ✅ Informativa privacy (`docs/privacy.html`), testi dello store (`metadata.md`) e risposte ai questionari (`review.md`) aggiornati
- ✅ App AdMob "Rotella Ostetrica" (iOS, `ca-app-pub-7196526664587641~2045994540`) e unità **Banner in basso** (`ca-app-pub-7196526664587641/5862996805`), già nelle impostazioni Release
- 👤 Dopo l'uscita sullo store: AdMob → App → Rotella Ostetrica → **Aggiungi store**, per avviare la revisione di AdMob (fino ad allora la pubblicazione di annunci è limitata)
- ✅ Messaggio GDPR "Rotella Ostetrica — consenso pubblicità iOS" pubblicato (6 lingue, pulsante "Non acconsento" attivo, URL privacy impostato)
- ✅ Classificazione massima dei contenuti degli annunci **G** (solo per questa app)
- 👤 `app-ads.txt`: AdMob lo cerca nella radice del dominio del sito sviluppatore indicato sullo store (vedi sotto)
- 👤 App Store Connect: aggiorna descrizione e testo promozionale, **Privacy dell'app** (vedi `review.md`), classificazione per età ("Pubblicità: Sì"), poi carica la build **1.0 (3)**

## 5. Invio
- 👤 (Consigliato) Prova la build 2 su TestFlight con il tuo iPhone
- 👤 Pagina versione 1.0 → Build → seleziona **1.0 (11)** → "Aggiungi per la revisione" → Invia
- Tempi tipici di revisione: 24–48 ore

## Prossime versioni
- Aumenta `CURRENT_PROJECT_VERSION` (numero di build) a ogni upload, `MARKETING_VERSION` per ogni nuova versione pubblica.
- Screenshot: `ios/AppStore/make_screenshots.sh` li rigenera tutti (usa i simulatori iPhone 18 Pro Max e iPad Pro 13").
- Upload da terminale: archivio senza firma + export con firma automatica (non ci sono iPhone registrati sull'account, quindi la firma di sviluppo fallisce):
  ```bash
  xcodebuild -project ios/RotellaOstetrica.xcodeproj -scheme RotellaOstetrica -configuration Release \
    -destination 'generic/platform=iOS' -archivePath ios/build/RotellaOstetrica.xcarchive CODE_SIGNING_ALLOWED=NO archive
  # i framework di Google restano con una firma ad hoc che l'export non sostituisce: va tolta
  for f in ios/build/RotellaOstetrica.xcarchive/Products/Applications/RotellaOstetrica.app/Frameworks/*.framework; do codesign --remove-signature "$f"; done
  xcodebuild -exportArchive -archivePath ios/build/RotellaOstetrica.xcarchive -exportPath ios/build/upload \
    -exportOptionsPlist ios/AppStore/UploadOptions.plist -allowProvisioningUpdates
  ```
