# Pubblicazione su App Store — checklist

Stato al 4 dicembre 2026. ✅ fatto · 👤 da fare a mano (serve il tuo account o una tua decisione)

## 1. App e build
- ✅ Bundle ID `com.davidesbalzer.rotellaostetrica`, team `HQ4767F378`
- ✅ Scheda dell'app creata su App Store Connect
- ✅ Manifesto privacy (`PrivacyInfo.xcprivacy`) e dichiarazione sulla crittografia nella build
- ✅ Avviso "strumento informativo" nell'app (linea guida 1.4.1 per le app mediche)
- ✅ Build **1.0 (2)** caricata: è quella da inviare in revisione (la build 1 non ha l'ultima correzione del formato data)

## 2. Privacy policy e pagina di supporto
- ✅ Pagine pronte in `docs/` (`index.html` supporto, `privacy.html` privacy), in italiano e inglese
- 👤 Sostituisci `SUPPORT_EMAIL` in `docs/index.html` e `docs/privacy.html` con l'indirizzo che vuoi rendere pubblico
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

## 5. Invio
- 👤 (Consigliato) Prova la build 2 su TestFlight con il tuo iPhone
- 👤 Pagina versione 1.0 → Build → seleziona **1.0 (2)** → "Aggiungi per la revisione" → Invia
- Tempi tipici di revisione: 24–48 ore

## Prossime versioni
- Aumenta `CURRENT_PROJECT_VERSION` (numero di build) a ogni upload, `MARKETING_VERSION` per ogni nuova versione pubblica.
- Screenshot: `ios/AppStore/make_screenshots.sh` li rigenera tutti (usa i simulatori iPhone 18 Pro Max e iPad Pro 13").
- Upload da terminale: archivio senza firma + export con firma automatica (non ci sono iPhone registrati sull'account, quindi la firma di sviluppo fallisce):
  ```bash
  xcodebuild -project ios/RotellaOstetrica.xcodeproj -scheme RotellaOstetrica -configuration Release \
    -destination 'generic/platform=iOS' -archivePath ios/build/RotellaOstetrica.xcarchive CODE_SIGNING_ALLOWED=NO archive
  xcodebuild -exportArchive -archivePath ios/build/RotellaOstetrica.xcarchive -exportPath ios/build/upload \
    -exportOptionsPlist ios/AppStore/UploadOptions.plist -allowProvisioningUpdates
  ```
