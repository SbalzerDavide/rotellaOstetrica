# Risposte ai questionari di App Store Connect

## Privacy dell'app (App Store → Privacy dell'app)
- **Raccogli dati da questa app?** → **No, non raccogliamo dati da questa app.**
  L'app non ha server, analytics, SDK di terze parti né pubblicità; la data dell'ultima mestruazione resta in `UserDefaults` sul dispositivo. Il file `PrivacyInfo.xcprivacy` nell'app dichiara lo stesso.

## Classificazione per età (Informazioni sull'app → Classificazione per età)
Rispondi **No / Nessuno** a tutte le domande (violenza, contenuti sessuali, linguaggio, gioco d'azzardo, droghe, contenuti medici/trattamenti, contenuti generati dagli utenti, chat, accesso web libero, pubblicità…).
- Per "Informazioni mediche o sul trattamento": **No**. L'app esegue un calcolo di date, non fornisce informazioni mediche né consigli terapeutici.
- Risultato atteso: **4+**.

## Dispositivo medico regolamentato
Se App Store Connect chiede se l'app è un dispositivo medico regolamentato (UE/Regno Unito/USA): **No**. È un calcolatore di date con finalità informative, non fa diagnosi né monitoraggio.

## Stato di commerciante (Digital Services Act, obbligatorio per distribuire nell'UE)
In Business → **Conformità DSA** devi dichiarare se sei un commerciante.
- App gratuita, senza acquisti, pubblicata come privato → normalmente **Non commerciante**.
- Se sei commerciante, Apple mostrerà pubblicamente indirizzo, telefono ed email sulla pagina dello store. Se hai dubbi, decidi tu o chiedi a un consulente: non posso farlo io per te.

## Conformità all'esportazione
Già dichiarata nella build (`ITSAppUsesNonExemptEncryption = NO`): non ti verrà chiesto niente.

## Informazioni per la revisione (Versione → Informazioni per la revisione dell'app)
- **Accesso richiesto**: deseleziona "È richiesto l'accesso" (l'app non ha login).
- **Contatto**: nome, telefono ed email tuoi (visibili solo ad Apple).
- **Note** (incollale così):

```
Rotella Ostetrica is a pregnancy date calculator (Naegele's rule: LMP + 280 days). No login, no network access, no data collection.

How to test:
1. On the "Pregnancy" tab, tap the date row and pick a last menstrual period date (e.g. about 5 months ago), then confirm.
2. The summary shows today's gestational age, trimester and due date.
3. Switch to "Expected delivery date" to enter the due date instead.
4. The "Calculations" tab computes the gestational age on any date and the date for a given gestational age.

The app shows a disclaimer that it is for information only and does not replace a doctor or midwife.
```
