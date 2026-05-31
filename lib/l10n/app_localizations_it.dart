// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appName => 'Kaloriai';

  @override
  String get login => 'Accedi';

  @override
  String get register => 'Registrati';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get name => 'Nome completo';

  @override
  String get forgotPassword => 'Password dimenticata';

  @override
  String get noAccount => 'Non hai un account? Registrati';

  @override
  String get hasAccount => 'Hai già un account? Accedi';

  @override
  String get continueJourney =>
      'Continua il tuo viaggio fitness da dove l\'hai lasciato 🚀';

  @override
  String get trackEnergy =>
      'Traccia la tua energia e raggiungi i tuoi obiettivi 💪';

  @override
  String get daily => 'Giornaliero';

  @override
  String get assistant => 'Assistente';

  @override
  String get statistics => 'Statistiche';

  @override
  String get profile => 'Profilo';

  @override
  String get logout => 'Esci';

  @override
  String get addMeal => 'Aggiungi Pasto';

  @override
  String get mealTitle => 'Titolo';

  @override
  String get mealDescription => 'Descrizione (opzionale)';

  @override
  String get content => 'Contenuto:';

  @override
  String get addNewItem => 'Aggiungi Nuovo Elemento';

  @override
  String get itemName => 'Nome Alimento';

  @override
  String get amount => 'Quantità';

  @override
  String get calories => 'Calorie';

  @override
  String get protein => 'Proteine';

  @override
  String get carbs => 'Carboidrati';

  @override
  String get totalCalories => 'Calorie Totali';

  @override
  String get totalProtein => 'Proteine Totali';

  @override
  String get totalCarbs => 'Carboidrati Totali';

  @override
  String get save => 'Salva';

  @override
  String get cancel => 'Annulla';

  @override
  String get delete => 'Elimina';

  @override
  String get edit => 'Modifica';

  @override
  String get weeklySummary => 'Riepilogo Settimanale';

  @override
  String get averageCalories => 'Calorie Medie';

  @override
  String get averageProtein => 'Proteine Medie';

  @override
  String get averageCarbs => 'Carboidrati Medi';

  @override
  String get subscription => 'Abbonamento';

  @override
  String get currentPlan => 'Piano Attuale';

  @override
  String get free => 'Gratuito';

  @override
  String get premium => 'Premium';

  @override
  String get premiumPlus => 'Premium Plus';

  @override
  String get monthly => 'Mensile';

  @override
  String get unlimited => 'Illimitato';

  @override
  String mealCredits(int count) {
    return '$count crediti pasto';
  }

  @override
  String aiQuestionCredits(int count) {
    return '$count domande assistente AI';
  }

  @override
  String get ads => 'Pubblicità';

  @override
  String get adFree => 'Esperienza senza pubblicità';

  @override
  String get prioritySupport => 'Supporto prioritario';

  @override
  String get advancedStats => 'Statistiche avanzate';

  @override
  String get specialAiRecommendations => 'Raccomandazioni AI speciali';

  @override
  String get support24_7 => 'Supporto 24/7';

  @override
  String get earnCredits => 'Guadagna Crediti';

  @override
  String get watchAd => 'Guarda Pubblicità';

  @override
  String get watchAdToEarn => 'Guadagna crediti guardando pubblicità';

  @override
  String get earnMealCredit => 'Guadagna credito pasto';

  @override
  String get earnAiCredit => 'Guadagna credito domanda AI';

  @override
  String canWatchIn(int hours, int minutes) {
    return 'Non puoi guardare pubblicità in questo momento. Riprova tra $hours ore $minutes minuti.';
  }

  @override
  String get settings => 'Impostazioni';

  @override
  String get dailyCalorieGoal => 'Obiettivo Calorie Giornaliere';

  @override
  String get activityLevel => 'Livello di Attività';

  @override
  String get language => 'Lingua';

  @override
  String get selectLanguage => 'Seleziona Lingua';

  @override
  String get turkish => 'Türkçe';

  @override
  String get english => 'English';

  @override
  String get german => 'Deutsch';

  @override
  String get italian => 'Italiano';

  @override
  String get french => 'Français';

  @override
  String get messages => 'Messaggi';

  @override
  String get noMessages => 'Nessun messaggio ancora';

  @override
  String get adminPanel => 'Pannello Admin';

  @override
  String get users => 'Utenti';

  @override
  String get totalUsers => 'Utenti Totali';

  @override
  String get activeUsers => 'Utenti Attivi';

  @override
  String get sendMessage => 'Invia Messaggio';

  @override
  String get bulkMessage => 'Messaggio di Massa';

  @override
  String get scheduledMessage => 'Messaggio Programmato';

  @override
  String get messageTitle => 'Titolo Messaggio';

  @override
  String get messageBody => 'Contenuto Messaggio';

  @override
  String get selectDateTime => 'Seleziona Data e Ora';

  @override
  String get createScheduledMessage => 'Crea Messaggio Programmato';

  @override
  String get scheduledMessages => 'Messaggi Programmati';

  @override
  String get noScheduledMessages => 'Nessun messaggio programmato ancora';

  @override
  String get pending => 'In Attesa';

  @override
  String get sent => 'Inviato';

  @override
  String get cancelled => 'Annullato';

  @override
  String get cancelMessage => 'Annulla';

  @override
  String get aiAssistant => 'Assistente AI';

  @override
  String get typeMessage => 'Scrivi il tuo messaggio...';

  @override
  String get send => 'Invia';

  @override
  String get noCredits => 'Non hai più crediti domande AI';

  @override
  String get error => 'Errore';

  @override
  String get success => 'Successo';

  @override
  String get loading => 'Caricamento...';

  @override
  String get required => 'Obbligatorio';

  @override
  String get invalidEmail => 'Inserisci un\'email valida';

  @override
  String get passwordTooShort => 'Inserisci almeno 6 caratteri';

  @override
  String get nameRequired => 'Il nome è obbligatorio';

  @override
  String get todayMeals => 'Pasti di Oggi';

  @override
  String get noMealsToday => 'Nessun pasto aggiunto per oggi ancora';

  @override
  String get addFirstMeal => 'Aggiungi il tuo primo pasto e inizia!';

  @override
  String get forgotPasswordTitle => 'Password Dimenticata';

  @override
  String get forgotPasswordMessage =>
      'Ti invieremo un link per reimpostare la password al tuo indirizzo email.';

  @override
  String get sendResetLink => 'Invia Link di Reset';

  @override
  String get resetLinkSent => 'Link di reset inviato';

  @override
  String get checkEmail => 'Controlla la tua email';

  @override
  String get about => 'Informazioni';

  @override
  String get appVersion => 'Versione app e informazioni';

  @override
  String get appInfo =>
      'App per il tracciamento delle calorie\nVersione: 1.0.0';

  @override
  String get ok => 'OK';

  @override
  String get notifications => 'Notifiche';

  @override
  String get notificationReminders =>
      'Promemoria pasti e riepiloghi giornalieri';

  @override
  String get notificationsEnabled => 'Notifiche abilitate 🔔';

  @override
  String get notificationsDisabled => 'Notifiche disabilitate 🔕';

  @override
  String get size => 'Dimensione';

  @override
  String get small => 'Piccolo';

  @override
  String get medium => 'Medio';

  @override
  String get large => 'Grande';

  @override
  String get selectPhoto => 'Seleziona Foto';

  @override
  String get camera => 'Fotocamera';

  @override
  String get gallery => 'Galleria';

  @override
  String get removePhoto => 'Rimuovi Foto';

  @override
  String get mealSaved => 'Pasto salvato';

  @override
  String get mealDeleted => 'Pasto eliminato';

  @override
  String get deleteMeal => 'Elimina Pasto';

  @override
  String get deleteMealConfirm => 'Sei sicuro di voler eliminare questo pasto?';

  @override
  String get yes => 'Sì';

  @override
  String get no => 'No';

  @override
  String get anonymousUser => 'Atleta Anonimo';

  @override
  String get subscriptionPackages => 'Pacchetti Abbonamento';

  @override
  String get perMonth => '/mese';

  @override
  String get purchase => 'Acquista';

  @override
  String get current => 'Attuale';

  @override
  String get earnCreditsDescription =>
      'Puoi guadagnare crediti pasto o crediti domanda AI guardando pubblicità';

  @override
  String get noCreditsMessage =>
      'Non hai più crediti domanda AI. Puoi guadagnare crediti guardando pubblicità dalla pagina Guadagna Crediti.';

  @override
  String get aiGreeting =>
      'Ciao! Analizziamo insieme i tuoi pasti. Come ti senti oggi?';

  @override
  String get selectMeal => 'Seleziona Pasto';

  @override
  String get selectMealToAsk => 'Seleziona il pasto su cui vuoi fare domande';

  @override
  String get noMealsToSelect => 'Nessun pasto ancora';

  @override
  String errorOccurred(String error) {
    return 'Errore: $error';
  }

  @override
  String get aboutMeal => 'Sto chiedendo di questo pasto';

  @override
  String get aiDietitianAssistant => 'Il Tuo Assistente Nutrizionista AI';

  @override
  String get analyzesMeals =>
      'Analizza i tuoi pasti e fornisce raccomandazioni';

  @override
  String get activityAndRoles => 'Attività e Ruoli';

  @override
  String get mostConsumed => 'Più consumato';

  @override
  String get statsLoadError => 'Impossibile caricare le statistiche';

  @override
  String errorOccurredWithDetails(String error) {
    return 'Scusa, si è verificato un errore. Per favore riprova. Errore: $error';
  }

  @override
  String get foodName => 'Nome Alimento';

  @override
  String get aiAnalyzing => 'AI sta analizzando...';

  @override
  String get dailyProteinGoal => 'Obiettivo Proteine Giornaliero';

  @override
  String get dailyCarbsGoal => 'Obiettivo Carboidrati Giornaliero';

  @override
  String get caloriesKcal => 'Calorie (kcal)';

  @override
  String get proteinGrams => 'Proteine (grammi)';

  @override
  String get carbsGrams => 'Carboidrati (grammi)';

  @override
  String get goalsUpdatedSuccessfully =>
      'Obiettivi aggiornati con successo! 🎯';

  @override
  String get activityLevelUpdated => 'Livello di attività aggiornato! 💪';

  @override
  String get dailyGoals => 'Obiettivi Giornalieri';

  @override
  String get watchAdEarnCredits => 'Guarda la Pubblicità, Guadagna Crediti!';

  @override
  String get earnCreditsPerAd =>
      'Guadagna 2 pasti + 2 crediti domande per pubblicità';

  @override
  String get currentCredits => 'I Tuoi Crediti Attuali';

  @override
  String get mealCredit => 'Credito Pasto';

  @override
  String get questionCredit => 'Credito Domanda';

  @override
  String get watchAdButton => 'Guarda la Pubblicità';

  @override
  String get earnedCredits => '🎉 Hai guadagnato 2 pasti + 2 crediti domande!';

  @override
  String cannotWatchAdNow(int hours) {
    return 'Non puoi guardare pubblicità fino a quando non passano 24 ore. Tempo rimanente: $hours ore';
  }

  @override
  String get needLogin => 'Devi effettuare l\'accesso';

  @override
  String get subscriptionTitle => 'Abbonamento';

  @override
  String get freePlan => 'Gratuito';

  @override
  String get freePlanPrice => '0₺';

  @override
  String get freePlanPeriod => 'Illimitato';

  @override
  String get freePlanFeatures1 => '5 crediti pasti';

  @override
  String get freePlanFeatures2 => '5 domande assistente AI';

  @override
  String get freePlanFeatures3 => 'Pubblicità';

  @override
  String get premiumPlanPrice => '199,99₺';

  @override
  String get premiumPlanPeriod => 'Mensile';

  @override
  String get premiumPlanFeatures1 => '100 crediti pasti';

  @override
  String get premiumPlanFeatures2 => '100 domande assistente AI';

  @override
  String get premiumPlanFeatures3 => 'Esperienza senza pubblicità';

  @override
  String get premiumPlanFeatures4 => 'Supporto prioritario';

  @override
  String get premiumPlusPlanPrice => '399,99₺';

  @override
  String get premiumPlusPlanFeatures1 => 'Crediti pasti illimitati';

  @override
  String get premiumPlusPlanFeatures2 => 'Domande assistente AI illimitate';

  @override
  String get premiumPlusPlanFeatures3 => 'Tutte le funzionalità Premium';

  @override
  String get premiumPlusPlanFeatures4 => 'Statistiche avanzate';

  @override
  String get premiumPlusPlanFeatures5 => 'Raccomandazioni AI speciali';

  @override
  String get premiumPlusPlanFeatures6 => 'Supporto 24/7';

  @override
  String get viewPackages => 'Visualizza pacchetti';

  @override
  String get myMessages => 'I Miei Messaggi';

  @override
  String get noMessagesYet => 'Nessun messaggio ancora';

  @override
  String get untitled => 'Senza titolo';

  @override
  String get close => 'Chiudi';

  @override
  String get deleteMessage => 'Elimina';

  @override
  String messageDeleteError(String error) {
    return 'Impossibile eliminare il messaggio: $error';
  }

  @override
  String get now => 'Ora';

  @override
  String minutesAgo(int minutes) {
    return '$minutes minuti fa';
  }

  @override
  String hoursAgo(int hours) {
    return '$hours ore fa';
  }

  @override
  String get yesterday => 'Ieri';

  @override
  String daysAgo(int days) {
    return '$days giorni fa';
  }

  @override
  String get adminPanelTitle => 'Pannello Admin';

  @override
  String get noAccess => 'Non hai accesso a questa pagina.';

  @override
  String get subscriptionStats => 'Statistiche Abbonamento';

  @override
  String get sendBulkMessage => 'Invia Messaggio di Massa';

  @override
  String get createScheduled => 'Crea Messaggio Programmato';

  @override
  String get scheduledMessagesList => 'Messaggi Programmati';

  @override
  String get deleteConfirm => 'Sei sicuro di voler eliminare questo messaggio?';

  @override
  String get mealAddedSuccessfully => 'Pasto aggiunto con successo! 🎉';

  @override
  String get selectMealOptional => 'Seleziona Pasto (Opzionale)';

  @override
  String askAboutMeal(String mealTitle) {
    return 'Chiedi su $mealTitle...';
  }

  @override
  String get askAiAssistant => 'Chiedi all\'assistente AI...';

  @override
  String get removeMealSelection => 'Rimuovi selezione pasto';

  @override
  String get typing => 'Sta scrivendo...';

  @override
  String get photo => 'Foto';

  @override
  String get description => 'Descrizione';

  @override
  String get totalCaloriesLabel => 'Calorie Totali';

  @override
  String get notificationsOn => 'Notifiche abilitate';

  @override
  String get notificationsOff => 'Notifiche disabilitate';

  @override
  String get appSettings => 'Impostazioni App';

  @override
  String get invalidEmailAddress => 'Inserisci un indirizzo email valido';

  @override
  String get passwordResetLinkSent =>
      'Il link di reset password è stato inviato al tuo indirizzo email.';

  @override
  String get okButton => 'OK';

  @override
  String get sendButton => 'Invia';

  @override
  String get cancelButton => 'Annulla';

  @override
  String get anErrorOccurred => 'Si è verificato un errore';

  @override
  String get pleaseTryAgain => 'Si è verificato un errore. Per favore riprova.';

  @override
  String unreadMessage(int count) {
    return '$count messaggi non letti';
  }

  @override
  String get adminMessages => 'Messaggi admin';

  @override
  String get titleAndPhotoRequired => 'Titolo e foto sono obbligatori';

  @override
  String get atLeastOneItemRequired => 'Devi aggiungere almeno un elemento';

  @override
  String get managementAndStatistics => 'Gestione e statistiche';

  @override
  String purchaseError(String error) {
    return 'Errore di acquisto: $error';
  }

  @override
  String subscriptionActivated(String type) {
    return '🎉 Il tuo abbonamento $type è stato attivato!';
  }

  @override
  String subscriptionActivationFailed(String error) {
    return 'Impossibile attivare l\'abbonamento: $error';
  }

  @override
  String nextAdWaitHours(int hours, int minutes) {
    return 'Devi aspettare $hours ore $minutes minuti per la prossima pubblicità';
  }

  @override
  String nextAdWaitMinutes(int minutes) {
    return 'Devi aspettare $minutes minuti per la prossima pubblicità';
  }

  @override
  String get adLoading => 'Caricamento pubblicità...';

  @override
  String get earnUnlimitedCredits =>
      'Puoi guadagnare crediti illimitati guardando pubblicità!';
}
