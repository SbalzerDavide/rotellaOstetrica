# Risposte ai questionari di App Store Connect

## Privacy dell'app (App Store → Privacy dell'app)
L'app usa Google AdMob (banner non personalizzato, nessuna richiesta ATT). La data della gravidanza resta sul dispositivo e non va dichiarata. Le voci sotto seguono il manifesto privacy dell'SDK Google (13.13) e la guida AdMob per le etichette di Apple.

- **Raccogli dati da questa app?** → **Sì**
- Tipi di dati, ciascuno **"Collegato all'identità: No"** salvo dove indicato, **"Usato per il tracciamento: No"**:

| Categoria Apple | Dato | Scopi | Collegato |
|---|---|---|---|
| Posizione | Posizione approssimativa | Pubblicità di terze parti, Analisi | Sì |
| Identificativi | ID dispositivo | Pubblicità di terze parti, Analisi | Sì |
| Dati di utilizzo | Interazione con il prodotto | Pubblicità di terze parti, Analisi | Sì |
| Dati di utilizzo | Dati pubblicitari | Pubblicità di terze parti, Analisi | Sì |
| Diagnostica | Dati sugli arresti anomali | Analisi | No |
| Diagnostica | Dati sulle prestazioni | Pubblicità di terze parti, Analisi | No |
| Diagnostica | Altri dati diagnostici | Pubblicità di terze parti, Analisi | No |

- **Tracciamento**: "No". Senza permesso ATT l'IDFA non è disponibile e gli annunci sono non personalizzati (`npa=1`). Il manifesto Google segna l'ID dispositivo come "tracking" perché copre anche le app che usano l'IDFA: se vuoi la scelta più prudente, segna "ID dispositivo → usato per il tracciamento", ma allora Apple si aspetta la richiesta ATT nell'app.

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
Rotella Ostetrica is a pregnancy date calculator (Naegele's rule: LMP + 280 days). No login. The app shows a non-personalized Google AdMob banner at the bottom of the screen; it does not request App Tracking Transparency because ads are non-personalized. In the EU/EEA/UK a Google consent form appears on first launch, and "Privacy preferences" on the Pregnancy screen reopens it. The pregnancy date stays on the device and is never sent to the ad network.

How to test:
1. On the "Pregnancy" tab, tap the date row and pick a last menstrual period date (e.g. about 5 months ago), then confirm.
2. The summary shows today's gestational age, trimester and due date.
3. Switch to "Expected delivery date" to enter the due date instead.
4. The "Calculations" tab computes the gestational age on any date and the date for a given gestational age.

The app shows a disclaimer that it is for information only and does not replace a doctor or midwife.
```
