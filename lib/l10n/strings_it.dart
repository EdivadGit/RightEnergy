import 'package:flutter/material.dart';
import '../models/appliance.dart';
import 'app_strings.dart';

class StringsIt extends AppStrings {
  const StringsIt();

  @override
  Locale get locale => const Locale('it');

  @override
  String get appTitle => 'Gestione energia EMS';

  @override
  String get navHome => 'Home';
  @override
  String get navWeekly => 'Settimanale';
  @override
  String get navSettings => 'Impostazioni';

  // ── Home ────────────────────────────────────────────────────────────────
  @override
  String get homeHeroTitle => 'La tua casa energetica';
  @override
  String get homeSolarExposure => 'Esposizione solare';
  @override
  String get homeGreenEnergy => 'Energia verde';
  @override
  String get homeGreenEnergySubtitle => 'Rete in tempo reale';
  @override
  String get homeGreenEnergyFooter => 'da fonti rinnovabili in rete';
  @override
  String get homeWhenToTurnOn => 'Quando accendere';
  @override
  String get homeNoSolarToday =>
      'Sole insufficiente per 1h continua oggi.\nEvita i dispositivi ad alto consumo.';
  @override
  String get homeWindowActive =>
      'Finestra solare attiva (≥1h).\nAvvia ora i dispositivi ad alto consumo.';
  @override
  String homePeakHourBadge(int peakPercent) =>
      'Finestra utile alle %hour%\n(picco giornaliero $peakPercent%).';
  @override
  String get homeNow => 'ORA';
  @override
  String get homeWindowAt => 'Finestra utile alle';
  @override
  String get homeWindowLabel => 'finestra';
  @override
  String get homePeakOfDay => 'del picco giornaliero';

  // ── Settings ────────────────────────────────────────────────────────────
  @override
  String get settingsTitle => 'Impostazioni';
  @override
  String get settingsSubtitle => 'Personalizza l\'app e gli avvisi';

  @override
  String get settingsLanguageSection => 'Lingua';
  @override
  String get settingsLanguageItalian => 'Italiano';
  @override
  String get settingsLanguageEnglish => 'Inglese';

  @override
  String get settingsThemeSection => 'Tema';
  @override
  String get settingsThemeSystem => 'Sistema';
  @override
  String get settingsThemeLight => 'Chiaro';
  @override
  String get settingsThemeDark => 'Scuro';

  @override
  String get settingsDevicesSection => 'Elettrodomestici';
  @override
  String get settingsDevicesHint =>
      'Seleziona gli elettrodomestici presenti in casa.';

  @override
  String get settingsNotificationsSection => 'Notifiche';
  @override
  String get settingsNotificationsEnable => 'Abilita notifiche';
  @override
  String get settingsNotificationsHint =>
      'Riceverai un avviso 2h prima del momento migliore per avviare lavatrice o lavastoviglie, e ogni sera alle 21 il piano del giorno seguente.';
  @override
  String get settingsNotificationsPermissionDenied =>
      'Permesso negato dal sistema — abilita le notifiche dalle impostazioni del dispositivo.';
  @override
  String get settingsNotificationsBatteryRestricted =>
      'Il dispositivo limita l\'attività in background. Le notifiche pianificate potrebbero non arrivare.';
  @override
  String get settingsNotificationsBatteryAction => 'Rimuovi restrizioni';

  @override
  String notifPreWindowTitle(String applianceLabel) =>
      'Tra 2h conviene avviare $applianceLabel';
  @override
  String notifPreWindowBody(String applianceLabel, String startHour) =>
      'Alle $startHour si apre la finestra solare ottimale per $applianceLabel. Preparati ad avviarlo per massimizzare l\'autoconsumo.';

  @override
  String get notifDailyPlanTitle => 'Piano di domani';
  @override
  String get notifDailyPlanIntro =>
      'Orari ottimali per i tuoi elettrodomestici:';

  // ── Weekly ──────────────────────────────────────────────────────────────
  @override
  String get weeklyTitle => 'Previsione Settimanale';
  @override
  String get weeklySubtitle => 'Pianifica i carichi intorno ai picchi solari';
  @override
  String get weeklyRefresh => 'Aggiorna';
  @override
  String get weeklyLoadError =>
      'Impossibile caricare le previsioni.\nControlla la connessione.';
  @override
  String get weeklyRetry => 'Riprova';
  @override
  String get weeklyOptimalScheduleToday => 'Programma Ottimale di Oggi';
  @override
  String weeklyOptimalScheduleForDay(String weekdayShort) =>
      'Programma Ottimale – $weekdayShort';
  @override
  String get weeklyDeviceWindowsHeader => 'FASCE OTTIMALI PER DISPOSITIVO';
  @override
  String get weeklyDeviceWindowsHint =>
      'Avvia ogni dispositivo nella sua finestra solare ideale.';
  @override
  String get weeklyNoDevices =>
      'Aggiungi dispositivi per vedere i suggerimenti personalizzati.';
  @override
  String get weeklyAnalysisTitle => 'Analisi Giornaliera';
  @override
  String get weeklyEstimatedSolarLabel => 'PRODUZIONE SOLARE STIMATA';
  @override
  String get weeklyInsightExcellent =>
      'Condizioni solari eccellenti. Hai abbastanza energia per alimentare tutti i dispositivi durante la finestra di picco senza dipendere dalla rete.';
  @override
  String get weeklyInsightGood =>
      'Buona produzione solare. Ottimizza i consumi nelle ore centrali della giornata per massimizzare il risparmio.';
  @override
  String get weeklyInsightModerate =>
      "Produzione solare moderata. Concentra l'uso dei dispositivi pesanti nelle ore di picco per ridurre la dipendenza dalla rete.";
  @override
  String get weeklyInsightPoor =>
      'Scarsa produzione solare oggi. Usa i dispositivi ad alta potenza con parsimonia e cerca di spostarli in orari notturni economici.';
  @override
  String get weeklyInsightCritical =>
      'Produzione solare molto limitata. Preferisci fasce notturne a tariffe ridotte per i carichi pesanti.';

  // ── Location ────────────────────────────────────────────────────────────
  @override
  String get locationCurrent => 'Posizione attuale';
  @override
  String get locationFallback => 'Roma (posizione default)';
  @override
  String get locationServiceDisabled =>
      'Servizio posizione disabilitato — dati per Roma';
  @override
  String get locationDenied => 'Posizione negata — dati per Roma';
  @override
  String get locationBlocked => 'Posizione bloccata — ';
  @override
  String get locationOpenSettings => 'Apri Impostazioni';

  // ── Weather ─────────────────────────────────────────────────────────────
  @override
  String get weatherUnavailable => 'Meteo --';
  @override
  String get weatherClear => 'Sereno';
  @override
  String get weatherMostlyClear => 'Quasi sereno';
  @override
  String get weatherPartlyCloudy => 'Parz. nuvoloso';
  @override
  String get weatherCloudy => 'Nuvoloso';
  @override
  String get weatherFog => 'Nebbia';
  @override
  String get weatherRain => 'Pioggia';
  @override
  String get weatherSnow => 'Neve';
  @override
  String get weatherShowers => 'Rovesci';
  @override
  String get weatherThunderstorm => 'Temporale';

  static const _weekdayNames = ['Lun', 'Mar', 'Mer', 'Gio', 'Ven', 'Sab', 'Dom'];

  @override
  String weekdayShort(DateTime date) {
    final now = DateTime.now();
    final isToday = date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
    if (isToday) return 'Oggi';
    return _weekdayNames[date.weekday - 1];
  }

  // ── Appliances ──────────────────────────────────────────────────────────
  @override
  String applianceCategory(ApplianceCategory c) => switch (c) {
        ApplianceCategory.lavastoviglie => 'Lavastoviglie',
        ApplianceCategory.lavatrice => 'Lavatrice',
        ApplianceCategory.forno => 'Forno',
        ApplianceCategory.condizionatore => 'Condizionatore',
        ApplianceCategory.automobile => 'Automobile',
      };

  @override
  String applianceCategoryShort(ApplianceCategory c) => switch (c) {
        ApplianceCategory.lavastoviglie => 'Lav.',
        ApplianceCategory.lavatrice => 'Latr.',
        ApplianceCategory.forno => 'Forno',
        ApplianceCategory.condizionatore => 'Cond.',
        ApplianceCategory.automobile => 'Auto',
      };
}
