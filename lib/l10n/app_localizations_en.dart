// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Kaloriai';

  @override
  String get login => 'Login';

  @override
  String get register => 'Sign Up';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get name => 'Full Name';

  @override
  String get forgotPassword => 'Forgot Password';

  @override
  String get noAccount => 'Don\'t have an account? Sign up';

  @override
  String get hasAccount => 'Already have an account? Login';

  @override
  String get continueJourney =>
      'Continue your fitness journey from where you left off 🚀';

  @override
  String get trackEnergy => 'Track your energy and reach your goals 💪';

  @override
  String get daily => 'Daily';

  @override
  String get assistant => 'Assistant';

  @override
  String get statistics => 'Statistics';

  @override
  String get profile => 'Profile';

  @override
  String get logout => 'Logout';

  @override
  String get addMeal => 'Add Meal';

  @override
  String get mealTitle => 'Title';

  @override
  String get mealDescription => 'Description (optional)';

  @override
  String get content => 'Content:';

  @override
  String get addNewItem => 'Add New Item';

  @override
  String get itemName => 'Food Name';

  @override
  String get amount => 'Amount';

  @override
  String get calories => 'Calories';

  @override
  String get protein => 'Protein';

  @override
  String get carbs => 'Carbohydrates';

  @override
  String get totalCalories => 'Total Calories';

  @override
  String get totalProtein => 'Total Protein';

  @override
  String get totalCarbs => 'Total Carbs';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get weeklySummary => 'Weekly Summary';

  @override
  String get averageCalories => 'Average Calories';

  @override
  String get averageProtein => 'Average Protein';

  @override
  String get averageCarbs => 'Average Carbs';

  @override
  String get subscription => 'Subscription';

  @override
  String get currentPlan => 'Current Plan';

  @override
  String get free => 'Free';

  @override
  String get premium => 'Premium';

  @override
  String get premiumPlus => 'Premium Plus';

  @override
  String get monthly => 'Monthly';

  @override
  String get unlimited => 'Unlimited';

  @override
  String mealCredits(int count) {
    return '$count meal credits';
  }

  @override
  String aiQuestionCredits(int count) {
    return '$count AI assistant questions';
  }

  @override
  String get ads => 'Ads';

  @override
  String get adFree => 'Ad-free experience';

  @override
  String get prioritySupport => 'Priority support';

  @override
  String get advancedStats => 'Advanced statistics';

  @override
  String get specialAiRecommendations => 'Special AI recommendations';

  @override
  String get support24_7 => '24/7 support';

  @override
  String get earnCredits => 'Earn Credits';

  @override
  String get watchAd => 'Watch Ad';

  @override
  String get watchAdToEarn => 'Earn credits by watching ads';

  @override
  String get earnMealCredit => 'Earn meal credit';

  @override
  String get earnAiCredit => 'Earn AI question credit';

  @override
  String canWatchIn(int hours, int minutes) {
    return 'You cannot watch ads right now. Try again in $hours hours $minutes minutes.';
  }

  @override
  String get settings => 'Settings';

  @override
  String get dailyCalorieGoal => 'Daily Calorie Goal';

  @override
  String get activityLevel => 'Activity Level';

  @override
  String get language => 'Language';

  @override
  String get selectLanguage => 'Select Language';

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
  String get noMessages => 'No messages yet';

  @override
  String get adminPanel => 'Admin Panel';

  @override
  String get users => 'Users';

  @override
  String get totalUsers => 'Total Users';

  @override
  String get activeUsers => 'Active Users';

  @override
  String get sendMessage => 'Send Message';

  @override
  String get bulkMessage => 'Bulk Message';

  @override
  String get scheduledMessage => 'Scheduled Message';

  @override
  String get messageTitle => 'Message Title';

  @override
  String get messageBody => 'Message Content';

  @override
  String get selectDateTime => 'Select Date and Time';

  @override
  String get createScheduledMessage => 'Create Scheduled Message';

  @override
  String get scheduledMessages => 'Scheduled Messages';

  @override
  String get noScheduledMessages => 'No scheduled messages yet';

  @override
  String get pending => 'Pending';

  @override
  String get sent => 'Sent';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get cancelMessage => 'Cancel';

  @override
  String get aiAssistant => 'AI Assistant';

  @override
  String get typeMessage => 'Type your message...';

  @override
  String get send => 'Send';

  @override
  String get noCredits => 'You have no AI question credits left';

  @override
  String get error => 'Error';

  @override
  String get success => 'Success';

  @override
  String get loading => 'Loading...';

  @override
  String get required => 'Required';

  @override
  String get invalidEmail => 'Enter a valid email';

  @override
  String get passwordTooShort => 'Enter at least 6 characters';

  @override
  String get nameRequired => 'Name is required';

  @override
  String get todayMeals => 'Today\'s Meals';

  @override
  String get noMealsToday => 'No meals added for today yet';

  @override
  String get addFirstMeal => 'Add your first meal and get started!';

  @override
  String get forgotPasswordTitle => 'Forgot Password';

  @override
  String get forgotPasswordMessage =>
      'We will send you a password reset link to your email address.';

  @override
  String get sendResetLink => 'Send Reset Link';

  @override
  String get resetLinkSent => 'Reset link sent';

  @override
  String get checkEmail => 'Check your email';

  @override
  String get about => 'About';

  @override
  String get appVersion => 'App version and information';

  @override
  String get appInfo => 'Calorie tracking app\nVersion: 1.0.0';

  @override
  String get ok => 'OK';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationReminders => 'Meal reminders and daily summaries';

  @override
  String get notificationsEnabled => 'Notifications enabled 🔔';

  @override
  String get notificationsDisabled => 'Notifications disabled 🔕';

  @override
  String get size => 'Size';

  @override
  String get small => 'Small';

  @override
  String get medium => 'Medium';

  @override
  String get large => 'Large';

  @override
  String get selectPhoto => 'Select Photo';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get removePhoto => 'Remove Photo';

  @override
  String get mealSaved => 'Meal saved';

  @override
  String get mealDeleted => 'Meal deleted';

  @override
  String get deleteMeal => 'Delete Meal';

  @override
  String get deleteMealConfirm => 'Are you sure you want to delete this meal?';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get anonymousUser => 'Anonymous Athlete';

  @override
  String get subscriptionPackages => 'Subscription Packages';

  @override
  String get perMonth => '/month';

  @override
  String get purchase => 'Purchase';

  @override
  String get current => 'Current';

  @override
  String get earnCreditsDescription =>
      'You can earn meal credits or AI question credits by watching ads';

  @override
  String get noCreditsMessage =>
      'You have no AI question credits left. You can earn credits by watching ads from the Earn Credits page.';

  @override
  String get aiGreeting =>
      'Hello! Let\'s analyze your meals together. How are you feeling today?';

  @override
  String get selectMeal => 'Select Meal';

  @override
  String get selectMealToAsk => 'Select the meal you want to ask about';

  @override
  String get noMealsToSelect => 'No meals yet';

  @override
  String errorOccurred(String error) {
    return 'Error: $error';
  }

  @override
  String get aboutMeal => 'I\'m asking about this meal';

  @override
  String get aiDietitianAssistant => 'Your AI Dietitian Assistant';

  @override
  String get analyzesMeals =>
      'Analyzes your meals and provides recommendations';

  @override
  String get activityAndRoles => 'Activity and Roles';

  @override
  String get mostConsumed => 'Most consumed';

  @override
  String get statsLoadError => 'Failed to load statistics';

  @override
  String errorOccurredWithDetails(String error) {
    return 'Sorry, an error occurred. Please try again. Error: $error';
  }

  @override
  String get foodName => 'Food Name';

  @override
  String get aiAnalyzing => 'AI analyzing...';

  @override
  String get dailyProteinGoal => 'Daily Protein Goal';

  @override
  String get dailyCarbsGoal => 'Daily Carbs Goal';

  @override
  String get caloriesKcal => 'Calories (kcal)';

  @override
  String get proteinGrams => 'Protein (grams)';

  @override
  String get carbsGrams => 'Carbs (grams)';

  @override
  String get goalsUpdatedSuccessfully => 'Goals updated successfully! 🎯';

  @override
  String get activityLevelUpdated => 'Activity level updated! 💪';

  @override
  String get dailyGoals => 'Daily Goals';

  @override
  String get watchAdEarnCredits => 'Watch Ad, Earn Credits!';

  @override
  String get earnCreditsPerAd => 'Earn 2 meal + 2 question credits per ad';

  @override
  String get currentCredits => 'Your Current Credits';

  @override
  String get mealCredit => 'Meal Credit';

  @override
  String get questionCredit => 'Question Credit';

  @override
  String get watchAdButton => 'Watch Ad';

  @override
  String get earnedCredits => '🎉 You earned 2 meal + 2 question credits!';

  @override
  String cannotWatchAdNow(int hours) {
    return 'You cannot watch ads again until 24 hours pass. Remaining time: $hours hours';
  }

  @override
  String get needLogin => 'You need to log in';

  @override
  String get subscriptionTitle => 'Subscription';

  @override
  String get freePlan => 'Free';

  @override
  String get freePlanPrice => '0₺';

  @override
  String get freePlanPeriod => 'Unlimited';

  @override
  String get freePlanFeatures1 => '5 meal credits';

  @override
  String get freePlanFeatures2 => '5 AI assistant questions';

  @override
  String get freePlanFeatures3 => 'Ads';

  @override
  String get premiumPlanPrice => '199.99₺';

  @override
  String get premiumPlanPeriod => 'Monthly';

  @override
  String get premiumPlanFeatures1 => '100 meal credits';

  @override
  String get premiumPlanFeatures2 => '100 AI assistant questions';

  @override
  String get premiumPlanFeatures3 => 'Ad-free experience';

  @override
  String get premiumPlanFeatures4 => 'Priority support';

  @override
  String get premiumPlusPlanPrice => '399.99₺';

  @override
  String get premiumPlusPlanFeatures1 => 'Unlimited meal credits';

  @override
  String get premiumPlusPlanFeatures2 => 'Unlimited AI assistant questions';

  @override
  String get premiumPlusPlanFeatures3 => 'All Premium features';

  @override
  String get premiumPlusPlanFeatures4 => 'Advanced statistics';

  @override
  String get premiumPlusPlanFeatures5 => 'Special AI recommendations';

  @override
  String get premiumPlusPlanFeatures6 => '24/7 support';

  @override
  String get viewPackages => 'View packages';

  @override
  String get myMessages => 'My Messages';

  @override
  String get noMessagesYet => 'No messages yet';

  @override
  String get untitled => 'Untitled';

  @override
  String get close => 'Close';

  @override
  String get deleteMessage => 'Delete';

  @override
  String messageDeleteError(String error) {
    return 'Failed to delete message: $error';
  }

  @override
  String get now => 'Now';

  @override
  String minutesAgo(int minutes) {
    return '$minutes minutes ago';
  }

  @override
  String hoursAgo(int hours) {
    return '$hours hours ago';
  }

  @override
  String get yesterday => 'Yesterday';

  @override
  String daysAgo(int days) {
    return '$days days ago';
  }

  @override
  String get adminPanelTitle => 'Admin Panel';

  @override
  String get noAccess => 'You do not have access to this page.';

  @override
  String get subscriptionStats => 'Subscription Statistics';

  @override
  String get sendBulkMessage => 'Send Bulk Message';

  @override
  String get createScheduled => 'Create Scheduled Message';

  @override
  String get scheduledMessagesList => 'Scheduled Messages';

  @override
  String get deleteConfirm => 'Are you sure you want to delete this message?';

  @override
  String get mealAddedSuccessfully => 'Meal added successfully! 🎉';

  @override
  String get selectMealOptional => 'Select Meal (Optional)';

  @override
  String askAboutMeal(String mealTitle) {
    return 'Ask about $mealTitle...';
  }

  @override
  String get askAiAssistant => 'Ask AI assistant...';

  @override
  String get removeMealSelection => 'Remove meal selection';

  @override
  String get typing => 'Typing...';

  @override
  String get photo => 'Photo';

  @override
  String get description => 'Description';

  @override
  String get totalCaloriesLabel => 'Total Calories';

  @override
  String get notificationsOn => 'Notifications enabled';

  @override
  String get notificationsOff => 'Notifications disabled';

  @override
  String get appSettings => 'App Settings';

  @override
  String get invalidEmailAddress => 'Enter a valid email address';

  @override
  String get passwordResetLinkSent =>
      'Password reset link has been sent to your email address.';

  @override
  String get okButton => 'OK';

  @override
  String get sendButton => 'Send';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get anErrorOccurred => 'An error occurred';

  @override
  String get pleaseTryAgain => 'An error occurred. Please try again.';

  @override
  String unreadMessage(int count) {
    return '$count unread messages';
  }

  @override
  String get adminMessages => 'Admin messages';

  @override
  String get titleAndPhotoRequired => 'Title and photo are required';

  @override
  String get atLeastOneItemRequired => 'You must add at least one item';

  @override
  String get managementAndStatistics => 'Management and statistics';

  @override
  String purchaseError(String error) {
    return 'Purchase error: $error';
  }

  @override
  String subscriptionActivated(String type) {
    return '🎉 Your $type subscription has been activated!';
  }

  @override
  String subscriptionActivationFailed(String error) {
    return 'Failed to activate subscription: $error';
  }

  @override
  String nextAdWaitHours(int hours, int minutes) {
    return 'You must wait $hours hours $minutes minutes for the next ad';
  }

  @override
  String nextAdWaitMinutes(int minutes) {
    return 'You must wait $minutes minutes for the next ad';
  }

  @override
  String get adLoading => 'Loading Ad...';

  @override
  String get earnUnlimitedCredits =>
      'You can earn unlimited credits by watching ads!';
}
