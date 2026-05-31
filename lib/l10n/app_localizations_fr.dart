// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Kaloriai';

  @override
  String get login => 'Connexion';

  @override
  String get register => 'S\'inscrire';

  @override
  String get email => 'Email';

  @override
  String get password => 'Mot de passe';

  @override
  String get name => 'Nom complet';

  @override
  String get forgotPassword => 'Mot de passe oublié';

  @override
  String get noAccount => 'Pas de compte? S\'inscrire';

  @override
  String get hasAccount => 'Déjà un compte? Se connecter';

  @override
  String get continueJourney =>
      'Continue ton parcours fitness là où tu l\'as laissé 🚀';

  @override
  String get trackEnergy => 'Suis ton énergie et atteins tes objectifs 💪';

  @override
  String get daily => 'Quotidien';

  @override
  String get assistant => 'Assistant';

  @override
  String get statistics => 'Statistiques';

  @override
  String get profile => 'Profil';

  @override
  String get logout => 'Déconnexion';

  @override
  String get addMeal => 'Ajouter un Repas';

  @override
  String get mealTitle => 'Titre';

  @override
  String get mealDescription => 'Description (optionnel)';

  @override
  String get content => 'Contenu:';

  @override
  String get addNewItem => 'Ajouter un Nouvel Élément';

  @override
  String get itemName => 'Nom de l\'Aliment';

  @override
  String get amount => 'Quantité';

  @override
  String get calories => 'Calories';

  @override
  String get protein => 'Protéines';

  @override
  String get carbs => 'Glucides';

  @override
  String get totalCalories => 'Calories Totales';

  @override
  String get totalProtein => 'Protéines Totales';

  @override
  String get totalCarbs => 'Glucides Totaux';

  @override
  String get save => 'Enregistrer';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get edit => 'Modifier';

  @override
  String get weeklySummary => 'Résumé Hebdomadaire';

  @override
  String get averageCalories => 'Calories Moyennes';

  @override
  String get averageProtein => 'Protéines Moyennes';

  @override
  String get averageCarbs => 'Glucides Moyens';

  @override
  String get subscription => 'Abonnement';

  @override
  String get currentPlan => 'Plan Actuel';

  @override
  String get free => 'Gratuit';

  @override
  String get premium => 'Premium';

  @override
  String get premiumPlus => 'Premium Plus';

  @override
  String get monthly => 'Mensuel';

  @override
  String get unlimited => 'Illimité';

  @override
  String mealCredits(int count) {
    return '$count crédits repas';
  }

  @override
  String aiQuestionCredits(int count) {
    return '$count questions assistant IA';
  }

  @override
  String get ads => 'Publicités';

  @override
  String get adFree => 'Expérience sans publicité';

  @override
  String get prioritySupport => 'Support prioritaire';

  @override
  String get advancedStats => 'Statistiques avancées';

  @override
  String get specialAiRecommendations => 'Recommandations IA spéciales';

  @override
  String get support24_7 => 'Support 24/7';

  @override
  String get earnCredits => 'Gagner des Crédits';

  @override
  String get watchAd => 'Regarder une Publicité';

  @override
  String get watchAdToEarn => 'Gagner des crédits en regardant des publicités';

  @override
  String get earnMealCredit => 'Gagner un crédit repas';

  @override
  String get earnAiCredit => 'Gagner un crédit question IA';

  @override
  String canWatchIn(int hours, int minutes) {
    return 'Tu ne peux pas regarder de publicités maintenant. Réessaye dans $hours heures $minutes minutes.';
  }

  @override
  String get settings => 'Paramètres';

  @override
  String get dailyCalorieGoal => 'Objectif Calorique Quotidien';

  @override
  String get activityLevel => 'Niveau d\'Activité';

  @override
  String get language => 'Langue';

  @override
  String get selectLanguage => 'Sélectionner la Langue';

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
  String get messages => 'Messages';

  @override
  String get noMessages => 'Aucun message pour le moment';

  @override
  String get adminPanel => 'Panneau Admin';

  @override
  String get users => 'Utilisateurs';

  @override
  String get totalUsers => 'Utilisateurs Totaux';

  @override
  String get activeUsers => 'Utilisateurs Actifs';

  @override
  String get sendMessage => 'Envoyer un Message';

  @override
  String get bulkMessage => 'Message de Masse';

  @override
  String get scheduledMessage => 'Message Programmée';

  @override
  String get messageTitle => 'Titre du Message';

  @override
  String get messageBody => 'Contenu du Message';

  @override
  String get selectDateTime => 'Sélectionner Date et Heure';

  @override
  String get createScheduledMessage => 'Créer un Message Programmée';

  @override
  String get scheduledMessages => 'Messages Programmées';

  @override
  String get noScheduledMessages => 'Aucun message programmée pour le moment';

  @override
  String get pending => 'En Attente';

  @override
  String get sent => 'Envoyé';

  @override
  String get cancelled => 'Annulé';

  @override
  String get cancelMessage => 'Annuler';

  @override
  String get aiAssistant => 'Assistant IA';

  @override
  String get typeMessage => 'Tapez votre message...';

  @override
  String get send => 'Envoyer';

  @override
  String get noCredits => 'Tu n\'as plus de crédits questions IA';

  @override
  String get error => 'Erreur';

  @override
  String get success => 'Succès';

  @override
  String get loading => 'Chargement...';

  @override
  String get required => 'Obligatoire';

  @override
  String get invalidEmail => 'Entrez un email valide';

  @override
  String get passwordTooShort => 'Entrez au moins 6 caractères';

  @override
  String get nameRequired => 'Le nom est obligatoire';

  @override
  String get todayMeals => 'Repas d\'Aujourd\'hui';

  @override
  String get noMealsToday => 'Aucun repas ajouté pour aujourd\'hui encore';

  @override
  String get addFirstMeal => 'Ajoute ton premier repas et commence!';

  @override
  String get forgotPasswordTitle => 'Mot de Passe Oublié';

  @override
  String get forgotPasswordMessage =>
      'Nous t\'enverrons un lien de réinitialisation de mot de passe à ton adresse email.';

  @override
  String get sendResetLink => 'Envoyer le Lien de Réinitialisation';

  @override
  String get resetLinkSent => 'Lien de réinitialisation envoyé';

  @override
  String get checkEmail => 'Vérifie ton email';

  @override
  String get about => 'À Propos';

  @override
  String get appVersion => 'Version de l\'app et informations';

  @override
  String get appInfo => 'Application de suivi des calories\nVersion: 1.0.0';

  @override
  String get ok => 'OK';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationReminders => 'Rappels de repas et résumés quotidiens';

  @override
  String get notificationsEnabled => 'Notifications activées 🔔';

  @override
  String get notificationsDisabled => 'Notifications désactivées 🔕';

  @override
  String get size => 'Taille';

  @override
  String get small => 'Petit';

  @override
  String get medium => 'Moyen';

  @override
  String get large => 'Grand';

  @override
  String get selectPhoto => 'Sélectionner une Photo';

  @override
  String get camera => 'Appareil Photo';

  @override
  String get gallery => 'Galerie';

  @override
  String get removePhoto => 'Retirer la Photo';

  @override
  String get mealSaved => 'Repas enregistré';

  @override
  String get mealDeleted => 'Repas supprimé';

  @override
  String get deleteMeal => 'Supprimer le Repas';

  @override
  String get deleteMealConfirm => 'Es-tu sûr de vouloir supprimer ce repas?';

  @override
  String get yes => 'Oui';

  @override
  String get no => 'Non';

  @override
  String get anonymousUser => 'Athlète Anonyme';

  @override
  String get subscriptionPackages => 'Forfaits d\'Abonnement';

  @override
  String get perMonth => '/mois';

  @override
  String get purchase => 'Acheter';

  @override
  String get current => 'Actuel';

  @override
  String get earnCreditsDescription =>
      'Tu peux gagner des crédits repas ou des crédits questions IA en regardant des publicités';

  @override
  String get noCreditsMessage =>
      'Tu n\'as plus de crédits questions IA. Tu peux gagner des crédits en regardant des publicités depuis la page Gagner des Crédits.';

  @override
  String get aiGreeting =>
      'Bonjour! Analysons ensemble tes repas. Comment te sens-tu aujourd\'hui?';

  @override
  String get selectMeal => 'Sélectionner un Repas';

  @override
  String get selectMealToAsk =>
      'Sélectionne le repas sur lequel tu veux poser des questions';

  @override
  String get noMealsToSelect => 'Aucun repas pour le moment';

  @override
  String errorOccurred(String error) {
    return 'Erreur: $error';
  }

  @override
  String get aboutMeal => 'Je pose des questions sur ce repas';

  @override
  String get aiDietitianAssistant => 'Ton Assistant Nutritionniste IA';

  @override
  String get analyzesMeals =>
      'Analyse tes repas et fournit des recommandations';

  @override
  String get activityAndRoles => 'Activité et Rôles';

  @override
  String get mostConsumed => 'Le plus consommé';

  @override
  String get statsLoadError => 'Impossible de charger les statistiques';

  @override
  String errorOccurredWithDetails(String error) {
    return 'Désolé, une erreur s\'est produite. Veuillez réessayer. Erreur: $error';
  }

  @override
  String get foodName => 'Nom de l\'Aliment';

  @override
  String get aiAnalyzing => 'IA analyse...';

  @override
  String get dailyProteinGoal => 'Objectif Protéines Quotidien';

  @override
  String get dailyCarbsGoal => 'Objectif Glucides Quotidien';

  @override
  String get caloriesKcal => 'Calories (kcal)';

  @override
  String get proteinGrams => 'Protéines (grammes)';

  @override
  String get carbsGrams => 'Glucides (grammes)';

  @override
  String get goalsUpdatedSuccessfully => 'Objectifs mis à jour avec succès! 🎯';

  @override
  String get activityLevelUpdated => 'Niveau d\'activité mis à jour! 💪';

  @override
  String get dailyGoals => 'Objectifs Quotidiens';

  @override
  String get watchAdEarnCredits => 'Regarde la Pub, Gagne des Crédits!';

  @override
  String get earnCreditsPerAd => 'Gagne 2 repas + 2 crédits questions par pub';

  @override
  String get currentCredits => 'Tes Crédits Actuels';

  @override
  String get mealCredit => 'Crédit Repas';

  @override
  String get questionCredit => 'Crédit Question';

  @override
  String get watchAdButton => 'Regarder la Pub';

  @override
  String get earnedCredits => '🎉 Tu as gagné 2 repas + 2 crédits questions!';

  @override
  String cannotWatchAdNow(int hours) {
    return 'Tu ne peux pas regarder de pub avant que 24 heures ne passent. Temps restant: $hours heures';
  }

  @override
  String get needLogin => 'Tu dois te connecter';

  @override
  String get subscriptionTitle => 'Abonnement';

  @override
  String get freePlan => 'Gratuit';

  @override
  String get freePlanPrice => '0₺';

  @override
  String get freePlanPeriod => 'Illimité';

  @override
  String get freePlanFeatures1 => '5 crédits repas';

  @override
  String get freePlanFeatures2 => '5 questions assistant IA';

  @override
  String get freePlanFeatures3 => 'Publicités';

  @override
  String get premiumPlanPrice => '199,99₺';

  @override
  String get premiumPlanPeriod => 'Mensuel';

  @override
  String get premiumPlanFeatures1 => '100 crédits repas';

  @override
  String get premiumPlanFeatures2 => '100 questions assistant IA';

  @override
  String get premiumPlanFeatures3 => 'Expérience sans pub';

  @override
  String get premiumPlanFeatures4 => 'Support prioritaire';

  @override
  String get premiumPlusPlanPrice => '399,99₺';

  @override
  String get premiumPlusPlanFeatures1 => 'Crédits repas illimités';

  @override
  String get premiumPlusPlanFeatures2 => 'Questions assistant IA illimitées';

  @override
  String get premiumPlusPlanFeatures3 => 'Toutes les fonctionnalités Premium';

  @override
  String get premiumPlusPlanFeatures4 => 'Statistiques avancées';

  @override
  String get premiumPlusPlanFeatures5 => 'Recommandations IA spéciales';

  @override
  String get premiumPlusPlanFeatures6 => 'Support 24/7';

  @override
  String get viewPackages => 'Voir les forfaits';

  @override
  String get myMessages => 'Mes Messages';

  @override
  String get noMessagesYet => 'Aucun message pour le moment';

  @override
  String get untitled => 'Sans titre';

  @override
  String get close => 'Fermer';

  @override
  String get deleteMessage => 'Supprimer';

  @override
  String messageDeleteError(String error) {
    return 'Impossible de supprimer le message: $error';
  }

  @override
  String get now => 'Maintenant';

  @override
  String minutesAgo(int minutes) {
    return 'il y a $minutes minutes';
  }

  @override
  String hoursAgo(int hours) {
    return 'il y a $hours heures';
  }

  @override
  String get yesterday => 'Hier';

  @override
  String daysAgo(int days) {
    return 'il y a $days jours';
  }

  @override
  String get adminPanelTitle => 'Panneau Admin';

  @override
  String get noAccess => 'Tu n\'as pas accès à cette page.';

  @override
  String get subscriptionStats => 'Statistiques d\'Abonnement';

  @override
  String get sendBulkMessage => 'Envoyer Message de Masse';

  @override
  String get createScheduled => 'Créer Message Programmée';

  @override
  String get scheduledMessagesList => 'Messages Programmées';

  @override
  String get deleteConfirm => 'Es-tu sûr de vouloir supprimer ce message?';

  @override
  String get mealAddedSuccessfully => 'Repas ajouté avec succès! 🎉';

  @override
  String get selectMealOptional => 'Sélectionner Repas (Optionnel)';

  @override
  String askAboutMeal(String mealTitle) {
    return 'Demander sur $mealTitle...';
  }

  @override
  String get askAiAssistant => 'Demander à l\'assistant IA...';

  @override
  String get removeMealSelection => 'Retirer la sélection de repas';

  @override
  String get typing => 'En train d\'écrire...';

  @override
  String get photo => 'Photo';

  @override
  String get description => 'Description';

  @override
  String get totalCaloriesLabel => 'Calories Totales';

  @override
  String get notificationsOn => 'Notifications activées';

  @override
  String get notificationsOff => 'Notifications désactivées';

  @override
  String get appSettings => 'Paramètres de l\'App';

  @override
  String get invalidEmailAddress => 'Entrer une adresse email valide';

  @override
  String get passwordResetLinkSent =>
      'Le lien de réinitialisation de mot de passe a été envoyé à ton adresse email.';

  @override
  String get okButton => 'OK';

  @override
  String get sendButton => 'Envoyer';

  @override
  String get cancelButton => 'Annuler';

  @override
  String get anErrorOccurred => 'Une erreur s\'est produite';

  @override
  String get pleaseTryAgain =>
      'Une erreur s\'est produite. Veuillez réessayer.';

  @override
  String unreadMessage(int count) {
    return '$count messages non lus';
  }

  @override
  String get adminMessages => 'Messages admin';

  @override
  String get titleAndPhotoRequired => 'Le titre et la photo sont requis';

  @override
  String get atLeastOneItemRequired => 'Tu dois ajouter au moins un élément';

  @override
  String get managementAndStatistics => 'Gestion et statistiques';

  @override
  String purchaseError(String error) {
    return 'Erreur d\'achat: $error';
  }

  @override
  String subscriptionActivated(String type) {
    return '🎉 Ton abonnement $type a été activé!';
  }

  @override
  String subscriptionActivationFailed(String error) {
    return 'Impossible d\'activer l\'abonnement: $error';
  }

  @override
  String nextAdWaitHours(int hours, int minutes) {
    return 'Tu dois attendre $hours heures $minutes minutes pour la prochaine pub';
  }

  @override
  String nextAdWaitMinutes(int minutes) {
    return 'Tu dois attendre $minutes minutes pour la prochaine pub';
  }

  @override
  String get adLoading => 'Chargement de la pub...';

  @override
  String get earnUnlimitedCredits =>
      'Tu peux gagner des crédits illimités en regardant des pubs!';
}
