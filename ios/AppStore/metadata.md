# Testi per App Store Connect

Da copiare nella pagina della versione (App Store → iOS App → 1.0). Limiti di Apple tra parentesi; i testi qui sotto li rispettano già.

## Informazioni sull'app (valide per tutte le versioni)

| Campo | Valore |
|---|---|
| Nome (30) | Rotella Ostetrica |
| Categoria principale | Medicina |
| Categoria secondaria | Salute e fitness |
| Prezzo | Gratis |
| Copyright | 2026 Davide Sbalzer |
| URL privacy policy | `https://sbalzerdavide.github.io/rotellaOstetrica/privacy.html` (vedi checklist, passo 2) |
| URL di supporto | `https://sbalzerdavide.github.io/rotellaOstetrica/` |

---

## 🇮🇹 Italiano (lingua principale)

**Sottotitolo (30)**
```
Calcolatore della gravidanza
```

**Testo promozionale (170)**
```
Calcola in un attimo epoca gestazionale e data presunta del parto partendo dall'ultima mestruazione. Semplice, veloce e senza account.
```

**Descrizione (4000)**
```
Rotella Ostetrica è la versione digitale della classica rotella usata da ostetriche e ginecologi per datare la gravidanza.

Inserisci il primo giorno dell'ultima mestruazione oppure la data presunta del parto: l'app calcola subito tutto il resto.

EPOCA GESTAZIONALE SEMPRE AGGIORNATA
• Settimane e giorni di gravidanza di oggi, in notazione ostetrica (es. 24+3)
• Trimestre in corso e avanzamento verso le 40 settimane
• Data presunta del parto e giorni mancanti al termine

CALCOLI RAPIDI
• Epoca gestazionale a una data qualsiasi, utile per programmare visite ed ecografie
• Data corrispondente a un'epoca gestazionale (es. quando si arriva a 37+0)

PRIVATA PER SCELTA
• Nessun account e nessun tracciamento
• La data che inserisci resta solo sul tuo dispositivo
• Gratuita grazie a un piccolo banner pubblicitario non personalizzato

PENSATA PER IOS
• Design nativo Liquid Glass, modalità scura, testo dinamico e VoiceOver
• Disponibile in italiano, inglese, spagnolo, francese, tedesco e portoghese

Il calcolo si basa sulla regola di Naegele (ultima mestruazione + 280 giorni). Rotella Ostetrica è uno strumento informativo e non sostituisce la valutazione di un medico o di un'ostetrica.
```

**Parole chiave (100 byte)**
```
epoca gestazionale,parto,DPP,UM,settimane,gestazione,trimestre,ginecologia,ostetricia,incinta
```

**Novità di questa versione**
```
Prima versione.
```

---

## 🇬🇧 English (aggiungi la lingua "Inglese (Regno Unito)" o "(USA)")

**Subtitle (30)**
```
Pregnancy due date calculator
```

**Promotional text (170)**
```
Instantly calculate gestational age and the estimated due date from the last menstrual period. Simple, fast, and no account needed.
```

**Description (4000)**
```
Rotella Ostetrica is the digital version of the classic pregnancy wheel used by midwives and obstetricians to date a pregnancy.

Enter the first day of the last menstrual period or the expected delivery date, and the app works out everything else.

GESTATIONAL AGE, ALWAYS UP TO DATE
• Today's weeks and days of pregnancy, in obstetric notation (e.g. 24+3)
• Current trimester and progress towards 40 weeks
• Estimated due date and days left until term

QUICK CALCULATIONS
• Gestational age on any date, handy for planning visits and scans
• The date matching a given gestational age (e.g. when you reach 37+0)

PRIVATE BY DESIGN
• No account and no tracking
• The date you enter never leaves your device
• Free, supported by a small non-personalized banner ad

BUILT FOR IOS
• Native Liquid Glass design, Dark Mode, Dynamic Type and VoiceOver
• Available in Italian, English, Spanish, French, German and Portuguese

Calculations use Naegele's rule (last menstrual period + 280 days). Rotella Ostetrica is for information only and does not replace the assessment of a doctor or midwife.
```

**Keywords (100 bytes)**
```
gestational age,obstetric wheel,midwife,weeks,trimester,LMP,EDD,OB,pregnant,gestation,naegele,baby
```

**What's New**
```
First release.
```

---

## Screenshot

In `screenshots/<lingua>/<dispositivo>/`, già nelle dimensioni richieste: caricali in quest'ordine (01 → 04).

| Cartella | Dove caricarli in App Store Connect | Dimensione |
|---|---|---|
| `it/iphone`, `en/iphone` | iPhone 6,9" | 1320 × 2868 |
| `it/ipad`, `en/ipad` | iPad 13" | 2064 × 2752 |

Gli screenshot senza cornice sono in `screenshots/raw/`. Per rigenerarli: `ios/AppStore/make_screenshots.sh`.

## Intestazione e risultati della ricerca (iOS 27)

In `creative/<lingua>/`, PNG senza trasparenza. In App Store Connect → pagina della versione → sezione con le schede "Intestazione" e "Risultati della ricerca": carica un file per scheda e per lingua.

| File | Scheda | Dimensione | Area sicura (x, y, l × a) |
|---|---|---|---|
| `header.png` | Intestazione | 3840 × 1646 (21:9) | 1097, 493, 1646 × 661 |
| `search.png` | Risultati della ricerca | 3840 × 2560 (3:2) | 836, 765, 2168 × 1030 |

Icona e frase stanno nell'area sicura; i telefoni ai lati dell'intestazione sono decorativi e possono essere tagliati. Verifica con l'anteprima di App Store Connect prima di inviare. Per rigenerarli: `ios/AppStore/make_screenshots.sh` (oppure `tools/creative.swift` da solo, vedi lo script).
