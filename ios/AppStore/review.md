# Risposte ai questionari di App Store Connect

## Privacy dell'app (App Store → Privacy dell'app)
L'app usa Google AdMob e chiede il permesso di tracciamento (ATT): annunci personalizzati solo con "Consenti", altrimenti non personalizzati. La data della gravidanza resta sul dispositivo e non va dichiarata. Le voci sotto seguono il manifesto privacy dell'SDK Google (13.13) e la guida AdMob per le etichette di Apple.

- **Raccogli dati da questa app?** → **Sì**
- Tipi di dati (segui il manifesto privacy dell'SDK Google):

| Categoria Apple | Dato | Scopi | Collegato | Tracciamento |
|---|---|---|---|---|
| Posizione | Posizione approssimativa | Pubblicità di terze parti, Analisi | Sì | **Sì** |
| Identificativi | ID dispositivo | Pubblicità di terze parti, Analisi | Sì | **Sì** |
| Dati di utilizzo | Interazione con il prodotto | Pubblicità di terze parti, Analisi | Sì | **Sì** |
| Dati di utilizzo | Dati pubblicitari | Pubblicità di terze parti, Analisi | Sì | **Sì** |
| Diagnostica | Dati sugli arresti anomali | Analisi | No | No |
| Diagnostica | Dati sulle prestazioni | Pubblicità di terze parti, Analisi | No | No |
| Diagnostica | Altri dati diagnostici | Pubblicità di terze parti, Analisi | No | No |

- **Tracciamento**: "Sì" (richiesto da Apple con la revisione del 7 dicembre 2026, Guideline 5.1.2(i)). L'app mostra prima il modulo GDPR (solo UE/SEE e Regno Unito) e subito dopo la richiesta ATT, sempre prima di avviare AdMob (ordine cambiato con la build 11 per la Guideline 5.1.1(iv) del 14 dicembre 2026); senza "Consenti" gli annunci restano non personalizzati (`npa=1`). Il manifesto privacy dell'app resta `NSPrivacyTracking = false`: con `true` Apple vuole almeno un dominio in `NSPrivacyTrackingDomains` (ITMS-91064 sulle build 6–8), e iOS bloccherebbe quei domini a chi nega il tracciamento, cioè anche gli annunci non personalizzati.

## Classificazione per età (Informazioni sull'app → Classificazione per età)
Rispondi **No / Nessuno** a tutte le domande (violenza, contenuti sessuali, linguaggio, gioco d'azzardo, droghe, contenuti medici/trattamenti, contenuti generati dagli utenti, chat, accesso web libero…), **tranne "Pubblicità": Sì** (l'app mostra un banner AdMob). Il risultato resta 4+; in AdMob imposta la classificazione massima dei contenuti degli annunci su "G" (vedi checklist).
- Per "Informazioni mediche o sul trattamento": **No**. L'app esegue un calcolo di date, non fornisce informazioni mediche né consigli terapeutici.
- Risultato atteso: **4+**.

## Dispositivo medico regolamentato
Se App Store Connect chiede se l'app è un dispositivo medico regolamentato (UE/Regno Unito/USA): **No**. È un calcolatore di date con finalità informative, non fa diagnosi né monitoraggio.

## Stato di commerciante (Digital Services Act, obbligatorio per distribuire nell'UE)
In Business → **Conformità DSA** devi dichiarare se sei un commerciante.
- Con la pubblicità l'app genera ricavi: in genere questo conta come attività commerciale (**Commerciante**). Hai già dichiarato "commerciante" in App Store Connect.
- Se sei commerciante, Apple mostrerà pubblicamente indirizzo, telefono ed email sulla pagina dello store. Se hai dubbi, decidi tu o chiedi a un consulente: non posso farlo io per te.

## Conformità all'esportazione
Già dichiarata nella build (`ITSAppUsesNonExemptEncryption = NO`): non ti verrà chiesto niente.

## Informazioni per la revisione (Versione → Informazioni per la revisione dell'app)
- **Accesso richiesto**: deseleziona "È richiesto l'accesso" (l'app non ha login).
- **Contatto**: nome, telefono ed email tuoi (visibili solo ad Apple).
- **Note** (incollale così):

```
Rotella Ostetrica is a pregnancy date calculator (Naegele's rule: LMP + 280 days). No login. The app shows a Google AdMob banner at the bottom of the screen.

Consent flow (Guideline 5.1.1(iv)): on first launch in the EU/EEA/UK the app first shows the Google GDPR consent form, then the App Tracking Transparency request ("Allow Rotella Ostetrica to track your activity..."). Outside the EU/EEA/UK there is no GDPR form and the ATT request is the first thing shown. In both cases the Google Mobile Ads SDK is started, and ads are requested, only after the ATT answer, so the GDPR form never asks again for tracking that was already denied with ATT. To review the EU variation, use a device or Apple Account located in an EU country (for example Italy). Ads are personalized only if the user taps "Allow"; otherwise they are requested as non-personalized. "Privacy preferences" on the Pregnancy screen reopens the GDPR form (EU/EEA/UK only). The pregnancy date stays on the device and is never sent to the ad network.

Medical sources (Guideline 1.4.1): the "Sources and calculation method" row at the bottom of both the Pregnancy and the Calculations tabs opens a screen that explains every calculation (due date = first day of the last menstrual period + 280 days, Naegele's rule; gestational age in completed weeks + days; trimester boundaries; post-term from 42+0) and links to its sources: ACOG Committee Opinion No. 700 (Methods for Estimating the Due Date), ACOG Committee Opinion No. 579 (Definition of Term Pregnancy), the ACOG patient FAQ "How Your Fetus Grows During Pregnancy" and MedlinePlus "Gestational age".

How to test:
1. On the "Pregnancy" tab, tap the date row and pick a last menstrual period date (e.g. about 5 months ago), then confirm.
2. The summary shows today's gestational age, trimester and due date.
3. Switch to "Expected delivery date" to enter the due date instead.
4. The "Calculations" tab computes the gestational age on any date and the date for a given gestational age.

The app shows a disclaimer that it is for information only and does not replace a doctor or midwife.
```
