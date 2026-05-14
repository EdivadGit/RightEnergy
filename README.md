# RightEnergy ⚡

> **Hackathon "App per C.E.R." — EMS – Energia e Mobilità Sostenibile APS**

**RightEnergy** aiuta i membri di una Comunità Energetica Rinnovabile (CER) a scegliere il momento giusto per accendere gli elettrodomestici di casa.  
L'idea è semplice ma potente: incrociare le previsioni meteo orarie con la percentuale di energia pulita istantanea nella rete elettrica, così da suggerire — o sconsigliare — l'avvio di lavatrice, lavastoviglie, forno e compagni.  
Zero account. Zero server. Zero costi ricorrenti.

---

## Piattaforme supportate

| Piattaforma | Stato                                         |
| ----------- | --------------------------------------------- |
| Android     | ✅ Supportata (min SDK 21 – Android 5.0+)     |
| iOS         | 🔧 Compilabile (configurazione base presente) |
| macOS       | 🔧 Compilabile (configurazione base presente) |
| Windows     | 🔧 Compilabile (configurazione base presente) |

La distribuzione ufficiale per il concorso è **Android**.

---

## Funzionalità implementate

### Obbligatorie

- **Home page dinamica** — grafica della casa con tutti gli elettrodomestici, ciascuno con lo stato consigliato in sovrimpressione (avvia ora / attendi).
- **Grafico produzione solare stimata** — curva giornaliera basata sulla radiazione solare prevista da Open-Meteo.
- **Grafico energia pulita nella rete** — torta con la percentuale di energia a bassa intensità di carbonio in tempo reale (via WattTime), con stima contestuale.
- **Gestione elettrodomestici** — schermata dedicata per aggiungere, modificare ed eliminare i dispositivi di casa con i relativi assorbimenti in watt.
- **Calendario settimanale** — vista a 7 giorni con percentuale di sole per ogni giornata; toccando un giorno si apre il dettaglio con la fascia oraria ideale e la timeline per ciascun elettrodomestico.

### Bonus

- **Notifiche locali pianificate** — l'app avvisa proattivamente quando è il momento migliore per avviare un elettrodomestico, anche a schermo spento.
- **Localizzazione automatica** — rileva la posizione GPS dell'utente per adattare le previsioni meteo alla propria città.
- **Supporto multilingua** — interfaccia disponibile in italiano e inglese con cambio dinamico in-app.
- **Tema chiaro/scuro** — selezionabile dall'utente nelle impostazioni.
- **Persistenza locale** — tutti i dati degli elettrodomestici sono salvati in un database SQLite on-device, senza necessità di connessione o account.

---

## Requisiti di sistema

| Requisito   | Versione minima      |
| ----------- | -------------------- |
| Flutter     | ≥ 3.32.0             |
| Dart SDK    | ≥ 3.11.5             |
| Java        | 17 (build Android)   |
| Android SDK | API 21 (Android 5.0) |

---

## Installazione e avvio

### 1. Clona il repository

```bash
git clone https://github.com/EdivadGit/RightEnergy.git
cd RightEnergy
```

### 2. Configura le variabili d'ambiente

Copia il file di esempio e inserisci le credenziali WattTime (facoltative — l'app funziona anche senza):

```bash
cp .env.example .env
```

Modifica `.env` con un editor e compila i campi `WATTTIME_USERNAME` e `WATTTIME_PASSWORD` se disponibili. Open-Meteo non richiede alcuna chiave.

### 3. Installa le dipendenze

```bash
flutter pub get
```

### 4. Esegui in modalità sviluppo

```bash
flutter run
```

### 5. Compila l'APK per Android

```bash
# APK debug
flutter build apk

# APK release (ottimizzato)
flutter build apk --release

# AAB per Google Play
flutter build appbundle --release
```

L'APK compilato si trova in:

```
build/app/outputs/flutter-apk/app-release.apk
```

---

## API e servizi esterni

### Open-Meteo

- **URL:** <https://open-meteo.com>
- **Licenza:** [Attribution 4.0 International (CC BY 4.0)](https://creativecommons.org/licenses/by/4.0/)
- **Costo:** Gratuito, senza chiave API
- **Utilizzo:** Previsioni meteo a 7 giorni (codice meteo, temperatura min/max, radiazione solare oraria) per la posizione GPS dell'utente. È l'unica fonte necessaria per il funzionamento base dell'app.

### WattTime

- **URL:** <https://watttime.org>
- **Costo:** Gratuito per uso non commerciale / ricerca (registrazione richiesta)
- **Utilizzo:** Segnale in tempo reale dell'intensità di carbonio della rete elettrica locale. Le credenziali sono opzionali: se assenti, la sezione energia pulita mostra un messaggio informativo. Possono essere configurate nell'app tramite la schermata Impostazioni.

> **Privacy:** nessun dato personale viene inviato a server terzi; le credenziali WattTime sono salvate esclusivamente in `SharedPreferences` locale sul dispositivo.

---

## SBOM – Software Bill of Materials

### Dipendenze di produzione

| Pacchetto                       | Versione    | Licenza      | Link                                                              |
| ------------------------------- | ----------- | ------------ | ----------------------------------------------------------------- |
| `cupertino_icons`               | ^1.0.8      | MIT          | [pub.dev](https://pub.dev/packages/cupertino_icons)               |
| `material_design_icons_flutter` | ^7.0.7296   | Apache 2.0   | [pub.dev](https://pub.dev/packages/material_design_icons_flutter) |
| `sqflite`                       | ^2.4.2      | MIT          | [pub.dev](https://pub.dev/packages/sqflite)                       |
| `sqflite_common_ffi`            | ^2.3.4      | MIT          | [pub.dev](https://pub.dev/packages/sqflite_common_ffi)            |
| `path`                          | ^1.9.1      | BSD-3-Clause | [pub.dev](https://pub.dev/packages/path)                          |
| `http`                          | ^1.3.0      | BSD-3-Clause | [pub.dev](https://pub.dev/packages/http)                          |
| `geolocator`                    | ^13.0.2     | MIT          | [pub.dev](https://pub.dev/packages/geolocator)                    |
| `flutter_svg`                   | ^2.0.0      | MIT          | [pub.dev](https://pub.dev/packages/flutter_svg)                   |
| `shared_preferences`            | ^2.3.0      | BSD-3-Clause | [pub.dev](https://pub.dev/packages/shared_preferences)            |
| `flutter_dotenv`                | ^5.2.1      | MIT          | [pub.dev](https://pub.dev/packages/flutter_dotenv)                |
| `flutter_local_notifications`   | ^17.2.3     | BSD-3-Clause | [pub.dev](https://pub.dev/packages/flutter_local_notifications)   |
| `timezone`                      | ^0.9.4      | MIT          | [pub.dev](https://pub.dev/packages/timezone)                      |
| `flutter_localizations`         | SDK Flutter | BSD-3-Clause | Flutter SDK                                                       |

Nessuna libreria con licenza proprietaria è presente nel progetto.

### Dipendenze di sviluppo

| Pacchetto                | Versione    | Licenza      | Link                                                       |
| ------------------------ | ----------- | ------------ | ---------------------------------------------------------- |
| `flutter_lints`          | ^6.0.0      | BSD-3-Clause | [pub.dev](https://pub.dev/packages/flutter_lints)          |
| `flutter_launcher_icons` | ^0.14.3     | MIT          | [pub.dev](https://pub.dev/packages/flutter_launcher_icons) |
| `flutter_test`           | SDK Flutter | BSD-3-Clause | Flutter SDK                                                |

---

## Struttura del progetto

```
ems_cer/
├── assets/
│   └── images/
│       ├── Casa.svg                      # Illustrazione SVG della casa
│       ├── logo.png                      # Logo app
│       └── elettrodomestici/             # Icone SVG on/off per ogni dispositivo
├── lib/
│   ├── main.dart                         # Entry point, inizializzazione app
│   ├── database/
│   │   └── database_helper.dart          # Gestione SQLite (CRUD elettrodomestici)
│   ├── l10n/
│   │   ├── app_strings.dart              # Interfaccia localizzazione
│   │   ├── strings_it.dart               # Stringhe in italiano
│   │   └── strings_en.dart               # Stringhe in inglese
│   ├── models/
│   │   ├── appliance.dart                # Modello elettrodomestico
│   │   ├── solar_estimator.dart          # Stima produzione solare oraria
│   │   ├── watttime_signal.dart          # Risposta API WattTime
│   │   ├── weather_condition.dart        # Enum condizioni meteo
│   │   └── weather_day.dart              # Previsione giornaliera
│   ├── screens/
│   │   ├── home_screen.dart              # Home: casa, grafici solare e rete
│   │   ├── main_scaffold.dart            # Scaffold principale con navigazione
│   │   ├── settings_screen.dart          # Impostazioni (tema, lingua, credenziali)
│   │   ├── splash_screen.dart            # Schermata di caricamento iniziale
│   │   └── weekly_screen.dart            # Calendario settimanale e timeline
│   ├── services/
│   │   ├── app_scope.dart                # InheritedWidget per lo stato globale
│   │   ├── appliance_repository.dart     # Accesso dati elettrodomestici
│   │   ├── local_notification_service.dart  # Inizializzazione notifiche locali
│   │   ├── locale_controller.dart        # Cambio lingua runtime
│   │   ├── location_service.dart         # Acquisizione coordinate GPS
│   │   ├── notification_scheduler.dart   # Pianificazione notifiche periodiche
│   │   ├── notification_service.dart     # Logica invio notifiche
│   │   ├── notifications_controller.dart # Orchestrazione notifiche
│   │   ├── theme_controller.dart         # Cambio tema chiaro/scuro
│   │   ├── watttime_service.dart         # Client API WattTime
│   │   └── weather_service.dart          # Client API Open-Meteo
│   ├── theme/
│   │   ├── app_brand_colors.dart         # Palette colori brand
│   │   ├── app_palette.dart              # Token colore chiari/scuri
│   │   └── app_theme.dart                # ThemeData Flutter
│   └── widgets/
│       └── app_card.dart                 # Card riutilizzabile
└── pubspec.yaml
```

---

## Video dimostrativo

Il video dimostrativo è incluso come file `demo.mp4` nella root del progetto.

---

## Licenza

Il codice sorgente di questo progetto è distribuito sotto licenza **MIT**.

```
MIT License

Copyright (c) 2026 Davide Bossi

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

---

## Contatti e riferimenti

Questo progetto è stato sviluppato per l'**Hackathon "App per C.E.R."**
