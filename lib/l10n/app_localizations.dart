import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('fr'),
    Locale('it'),
    Locale('tr'),
  ];

  /// Uygulama adı
  ///
  /// In tr, this message translates to:
  /// **'Kaloriai'**
  String get appName;

  /// No description provided for @login.
  ///
  /// In tr, this message translates to:
  /// **'Giriş Yap'**
  String get login;

  /// No description provided for @register.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt Ol'**
  String get register;

  /// No description provided for @email.
  ///
  /// In tr, this message translates to:
  /// **'E-posta'**
  String get email;

  /// No description provided for @password.
  ///
  /// In tr, this message translates to:
  /// **'Şifre'**
  String get password;

  /// No description provided for @name.
  ///
  /// In tr, this message translates to:
  /// **'Ad Soyad'**
  String get name;

  /// No description provided for @forgotPassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifremi Unuttum'**
  String get forgotPassword;

  /// No description provided for @noAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın yok mu? Kayıt ol'**
  String get noAccount;

  /// No description provided for @hasAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesabın var mı? Giriş yap'**
  String get hasAccount;

  /// No description provided for @continueJourney.
  ///
  /// In tr, this message translates to:
  /// **'Fitness yolculuğuna kaldığın yerden devam et 🚀'**
  String get continueJourney;

  /// No description provided for @trackEnergy.
  ///
  /// In tr, this message translates to:
  /// **'Enerjini takip et, hedeflerine ulaş 💪'**
  String get trackEnergy;

  /// No description provided for @daily.
  ///
  /// In tr, this message translates to:
  /// **'Günlük'**
  String get daily;

  /// No description provided for @assistant.
  ///
  /// In tr, this message translates to:
  /// **'Asistan'**
  String get assistant;

  /// No description provided for @statistics.
  ///
  /// In tr, this message translates to:
  /// **'İstatistikler'**
  String get statistics;

  /// No description provided for @profile.
  ///
  /// In tr, this message translates to:
  /// **'Profil'**
  String get profile;

  /// No description provided for @logout.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış'**
  String get logout;

  /// No description provided for @addMeal.
  ///
  /// In tr, this message translates to:
  /// **'Öğün Ekle'**
  String get addMeal;

  /// No description provided for @mealTitle.
  ///
  /// In tr, this message translates to:
  /// **'Başlık'**
  String get mealTitle;

  /// No description provided for @mealDescription.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama (opsiyonel)'**
  String get mealDescription;

  /// No description provided for @content.
  ///
  /// In tr, this message translates to:
  /// **'İçerik:'**
  String get content;

  /// No description provided for @addNewItem.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Öğe Ekle'**
  String get addNewItem;

  /// No description provided for @itemName.
  ///
  /// In tr, this message translates to:
  /// **'Besin Adı'**
  String get itemName;

  /// No description provided for @amount.
  ///
  /// In tr, this message translates to:
  /// **'Miktar'**
  String get amount;

  /// No description provided for @calories.
  ///
  /// In tr, this message translates to:
  /// **'Kalori'**
  String get calories;

  /// No description provided for @protein.
  ///
  /// In tr, this message translates to:
  /// **'Protein'**
  String get protein;

  /// No description provided for @carbs.
  ///
  /// In tr, this message translates to:
  /// **'Karbonhidrat'**
  String get carbs;

  /// No description provided for @totalCalories.
  ///
  /// In tr, this message translates to:
  /// **'Toplam Kalori'**
  String get totalCalories;

  /// No description provided for @totalProtein.
  ///
  /// In tr, this message translates to:
  /// **'Toplam Protein'**
  String get totalProtein;

  /// No description provided for @totalCarbs.
  ///
  /// In tr, this message translates to:
  /// **'Toplam Karbonhidrat'**
  String get totalCarbs;

  /// No description provided for @save.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get edit;

  /// No description provided for @weeklySummary.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık Özet'**
  String get weeklySummary;

  /// No description provided for @averageCalories.
  ///
  /// In tr, this message translates to:
  /// **'Ortalama Kalori'**
  String get averageCalories;

  /// No description provided for @averageProtein.
  ///
  /// In tr, this message translates to:
  /// **'Ortalama Protein'**
  String get averageProtein;

  /// No description provided for @averageCarbs.
  ///
  /// In tr, this message translates to:
  /// **'Ortalama Karbonhidrat'**
  String get averageCarbs;

  /// No description provided for @subscription.
  ///
  /// In tr, this message translates to:
  /// **'Abonelik'**
  String get subscription;

  /// No description provided for @currentPlan.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut Plan'**
  String get currentPlan;

  /// No description provided for @free.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz'**
  String get free;

  /// No description provided for @premium.
  ///
  /// In tr, this message translates to:
  /// **'Premium'**
  String get premium;

  /// No description provided for @premiumPlus.
  ///
  /// In tr, this message translates to:
  /// **'Premium Plus'**
  String get premiumPlus;

  /// No description provided for @monthly.
  ///
  /// In tr, this message translates to:
  /// **'Aylık'**
  String get monthly;

  /// No description provided for @unlimited.
  ///
  /// In tr, this message translates to:
  /// **'Sınırsız'**
  String get unlimited;

  /// No description provided for @mealCredits.
  ///
  /// In tr, this message translates to:
  /// **'{count} öğün ekleme hakkı'**
  String mealCredits(int count);

  /// No description provided for @aiQuestionCredits.
  ///
  /// In tr, this message translates to:
  /// **'{count} AI asistan sorusu'**
  String aiQuestionCredits(int count);

  /// No description provided for @ads.
  ///
  /// In tr, this message translates to:
  /// **'Reklamlar'**
  String get ads;

  /// No description provided for @adFree.
  ///
  /// In tr, this message translates to:
  /// **'Reklamsız deneyim'**
  String get adFree;

  /// No description provided for @prioritySupport.
  ///
  /// In tr, this message translates to:
  /// **'Öncelikli destek'**
  String get prioritySupport;

  /// No description provided for @advancedStats.
  ///
  /// In tr, this message translates to:
  /// **'Gelişmiş istatistikler'**
  String get advancedStats;

  /// No description provided for @specialAiRecommendations.
  ///
  /// In tr, this message translates to:
  /// **'Özel AI önerileri'**
  String get specialAiRecommendations;

  /// No description provided for @support24_7.
  ///
  /// In tr, this message translates to:
  /// **'7/24 destek'**
  String get support24_7;

  /// No description provided for @earnCredits.
  ///
  /// In tr, this message translates to:
  /// **'Hak Kazan'**
  String get earnCredits;

  /// No description provided for @watchAd.
  ///
  /// In tr, this message translates to:
  /// **'Reklam İzle'**
  String get watchAd;

  /// No description provided for @watchAdToEarn.
  ///
  /// In tr, this message translates to:
  /// **'Reklam izleyerek hak kazan'**
  String get watchAdToEarn;

  /// No description provided for @earnMealCredit.
  ///
  /// In tr, this message translates to:
  /// **'Öğün ekleme hakkı kazan'**
  String get earnMealCredit;

  /// No description provided for @earnAiCredit.
  ///
  /// In tr, this message translates to:
  /// **'AI sorusu hakkı kazan'**
  String get earnAiCredit;

  /// No description provided for @canWatchIn.
  ///
  /// In tr, this message translates to:
  /// **'Şu anda reklam izleyemezsiniz. {hours} saat {minutes} dakika sonra tekrar deneyin.'**
  String canWatchIn(int hours, int minutes);

  /// No description provided for @settings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settings;

  /// No description provided for @dailyCalorieGoal.
  ///
  /// In tr, this message translates to:
  /// **'Günlük Kalori Hedefi'**
  String get dailyCalorieGoal;

  /// No description provided for @activityLevel.
  ///
  /// In tr, this message translates to:
  /// **'Aktivite Seviyesi'**
  String get activityLevel;

  /// No description provided for @language.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get language;

  /// No description provided for @selectLanguage.
  ///
  /// In tr, this message translates to:
  /// **'Dil Seç'**
  String get selectLanguage;

  /// No description provided for @turkish.
  ///
  /// In tr, this message translates to:
  /// **'Türkçe'**
  String get turkish;

  /// No description provided for @english.
  ///
  /// In tr, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @german.
  ///
  /// In tr, this message translates to:
  /// **'Deutsch'**
  String get german;

  /// No description provided for @italian.
  ///
  /// In tr, this message translates to:
  /// **'Italiano'**
  String get italian;

  /// No description provided for @french.
  ///
  /// In tr, this message translates to:
  /// **'Français'**
  String get french;

  /// No description provided for @messages.
  ///
  /// In tr, this message translates to:
  /// **'Mesajlar'**
  String get messages;

  /// No description provided for @noMessages.
  ///
  /// In tr, this message translates to:
  /// **'Henüz mesaj yok'**
  String get noMessages;

  /// No description provided for @adminPanel.
  ///
  /// In tr, this message translates to:
  /// **'Admin Paneli'**
  String get adminPanel;

  /// No description provided for @users.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcılar'**
  String get users;

  /// No description provided for @totalUsers.
  ///
  /// In tr, this message translates to:
  /// **'Toplam Kullanıcı'**
  String get totalUsers;

  /// No description provided for @activeUsers.
  ///
  /// In tr, this message translates to:
  /// **'Aktif Kullanıcı'**
  String get activeUsers;

  /// No description provided for @sendMessage.
  ///
  /// In tr, this message translates to:
  /// **'Mesaj Gönder'**
  String get sendMessage;

  /// No description provided for @bulkMessage.
  ///
  /// In tr, this message translates to:
  /// **'Toplu Mesaj'**
  String get bulkMessage;

  /// No description provided for @scheduledMessage.
  ///
  /// In tr, this message translates to:
  /// **'Zamanlanmış Mesaj'**
  String get scheduledMessage;

  /// No description provided for @messageTitle.
  ///
  /// In tr, this message translates to:
  /// **'Mesaj Başlığı'**
  String get messageTitle;

  /// No description provided for @messageBody.
  ///
  /// In tr, this message translates to:
  /// **'Mesaj İçeriği'**
  String get messageBody;

  /// No description provided for @selectDateTime.
  ///
  /// In tr, this message translates to:
  /// **'Tarih ve Saat Seç'**
  String get selectDateTime;

  /// No description provided for @createScheduledMessage.
  ///
  /// In tr, this message translates to:
  /// **'Zamanlanmış Mesaj Oluştur'**
  String get createScheduledMessage;

  /// No description provided for @scheduledMessages.
  ///
  /// In tr, this message translates to:
  /// **'Zamanlanmış Mesajlar'**
  String get scheduledMessages;

  /// No description provided for @noScheduledMessages.
  ///
  /// In tr, this message translates to:
  /// **'Henüz zamanlanmış mesaj yok'**
  String get noScheduledMessages;

  /// No description provided for @pending.
  ///
  /// In tr, this message translates to:
  /// **'Bekliyor'**
  String get pending;

  /// No description provided for @sent.
  ///
  /// In tr, this message translates to:
  /// **'Gönderildi'**
  String get sent;

  /// No description provided for @cancelled.
  ///
  /// In tr, this message translates to:
  /// **'İptal Edildi'**
  String get cancelled;

  /// No description provided for @cancelMessage.
  ///
  /// In tr, this message translates to:
  /// **'İptal Et'**
  String get cancelMessage;

  /// No description provided for @aiAssistant.
  ///
  /// In tr, this message translates to:
  /// **'AI Asistan'**
  String get aiAssistant;

  /// No description provided for @typeMessage.
  ///
  /// In tr, this message translates to:
  /// **'Mesajınızı yazın...'**
  String get typeMessage;

  /// No description provided for @send.
  ///
  /// In tr, this message translates to:
  /// **'Gönder'**
  String get send;

  /// No description provided for @noCredits.
  ///
  /// In tr, this message translates to:
  /// **'AI sorusu hakkınız kalmadı'**
  String get noCredits;

  /// No description provided for @error.
  ///
  /// In tr, this message translates to:
  /// **'Hata'**
  String get error;

  /// No description provided for @success.
  ///
  /// In tr, this message translates to:
  /// **'Başarılı'**
  String get success;

  /// No description provided for @loading.
  ///
  /// In tr, this message translates to:
  /// **'Yükleniyor...'**
  String get loading;

  /// No description provided for @required.
  ///
  /// In tr, this message translates to:
  /// **'Zorunlu'**
  String get required;

  /// No description provided for @invalidEmail.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir e-posta girin'**
  String get invalidEmail;

  /// No description provided for @passwordTooShort.
  ///
  /// In tr, this message translates to:
  /// **'En az 6 karakter girin'**
  String get passwordTooShort;

  /// No description provided for @nameRequired.
  ///
  /// In tr, this message translates to:
  /// **'Ad zorunlu'**
  String get nameRequired;

  /// No description provided for @todayMeals.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü Öğünlerin'**
  String get todayMeals;

  /// No description provided for @noMealsToday.
  ///
  /// In tr, this message translates to:
  /// **'Henüz bugün için öğün eklenmemiş'**
  String get noMealsToday;

  /// No description provided for @addFirstMeal.
  ///
  /// In tr, this message translates to:
  /// **'İlk öğününü ekle ve başla!'**
  String get addFirstMeal;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In tr, this message translates to:
  /// **'Şifremi Unuttum'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordMessage.
  ///
  /// In tr, this message translates to:
  /// **'E-posta adresinize şifre sıfırlama bağlantısı göndereceğiz.'**
  String get forgotPasswordMessage;

  /// No description provided for @sendResetLink.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırlama Bağlantısı Gönder'**
  String get sendResetLink;

  /// No description provided for @resetLinkSent.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırlama bağlantısı gönderildi'**
  String get resetLinkSent;

  /// No description provided for @checkEmail.
  ///
  /// In tr, this message translates to:
  /// **'E-postanızı kontrol edin'**
  String get checkEmail;

  /// No description provided for @about.
  ///
  /// In tr, this message translates to:
  /// **'Hakkında'**
  String get about;

  /// No description provided for @appVersion.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama versiyonu ve bilgileri'**
  String get appVersion;

  /// No description provided for @appInfo.
  ///
  /// In tr, this message translates to:
  /// **'Kalori takip uygulaması\nVersiyon: 1.0.0'**
  String get appInfo;

  /// No description provided for @ok.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get ok;

  /// No description provided for @notifications.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler'**
  String get notifications;

  /// No description provided for @notificationReminders.
  ///
  /// In tr, this message translates to:
  /// **'Öğün hatırlatmaları ve günlük özetler'**
  String get notificationReminders;

  /// No description provided for @notificationsEnabled.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler açıldı 🔔'**
  String get notificationsEnabled;

  /// No description provided for @notificationsDisabled.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler kapatıldı 🔕'**
  String get notificationsDisabled;

  /// No description provided for @size.
  ///
  /// In tr, this message translates to:
  /// **'Boyut'**
  String get size;

  /// No description provided for @small.
  ///
  /// In tr, this message translates to:
  /// **'Küçük'**
  String get small;

  /// No description provided for @medium.
  ///
  /// In tr, this message translates to:
  /// **'Orta'**
  String get medium;

  /// No description provided for @large.
  ///
  /// In tr, this message translates to:
  /// **'Büyük'**
  String get large;

  /// No description provided for @selectPhoto.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf Seç'**
  String get selectPhoto;

  /// No description provided for @camera.
  ///
  /// In tr, this message translates to:
  /// **'Kamera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In tr, this message translates to:
  /// **'Galeri'**
  String get gallery;

  /// No description provided for @removePhoto.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafı Kaldır'**
  String get removePhoto;

  /// No description provided for @mealSaved.
  ///
  /// In tr, this message translates to:
  /// **'Öğün kaydedildi'**
  String get mealSaved;

  /// No description provided for @mealDeleted.
  ///
  /// In tr, this message translates to:
  /// **'Öğün silindi'**
  String get mealDeleted;

  /// No description provided for @deleteMeal.
  ///
  /// In tr, this message translates to:
  /// **'Öğünü Sil'**
  String get deleteMeal;

  /// No description provided for @deleteMealConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Bu öğünü silmek istediğinizden emin misiniz?'**
  String get deleteMealConfirm;

  /// No description provided for @yes.
  ///
  /// In tr, this message translates to:
  /// **'Evet'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In tr, this message translates to:
  /// **'Hayır'**
  String get no;

  /// No description provided for @anonymousUser.
  ///
  /// In tr, this message translates to:
  /// **'İsimsiz Sporcu'**
  String get anonymousUser;

  /// No description provided for @subscriptionPackages.
  ///
  /// In tr, this message translates to:
  /// **'Abonelik Paketleri'**
  String get subscriptionPackages;

  /// No description provided for @perMonth.
  ///
  /// In tr, this message translates to:
  /// **'/ay'**
  String get perMonth;

  /// No description provided for @purchase.
  ///
  /// In tr, this message translates to:
  /// **'Satın Al'**
  String get purchase;

  /// No description provided for @current.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut'**
  String get current;

  /// No description provided for @earnCreditsDescription.
  ///
  /// In tr, this message translates to:
  /// **'Reklam izleyerek öğün ekleme veya AI sorusu hakkı kazanabilirsiniz'**
  String get earnCreditsDescription;

  /// No description provided for @noCreditsMessage.
  ///
  /// In tr, this message translates to:
  /// **'AI soru hakkınız kalmadı. Hak kazan sayfasından reklam izleyerek hak kazanabilirsiniz.'**
  String get noCreditsMessage;

  /// No description provided for @aiGreeting.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba! Öğünlerini birlikte analiz edelim. Bugün nasıl hissediyorsun?'**
  String get aiGreeting;

  /// No description provided for @selectMeal.
  ///
  /// In tr, this message translates to:
  /// **'Öğün Seç'**
  String get selectMeal;

  /// No description provided for @selectMealToAsk.
  ///
  /// In tr, this message translates to:
  /// **'Hakkında soru sormak istediğin öğünü seç'**
  String get selectMealToAsk;

  /// No description provided for @noMealsToSelect.
  ///
  /// In tr, this message translates to:
  /// **'Henüz öğün yok'**
  String get noMealsToSelect;

  /// No description provided for @errorOccurred.
  ///
  /// In tr, this message translates to:
  /// **'Hata: {error}'**
  String errorOccurred(String error);

  /// No description provided for @aboutMeal.
  ///
  /// In tr, this message translates to:
  /// **'Bu öğün hakkında soruyorum'**
  String get aboutMeal;

  /// No description provided for @aiDietitianAssistant.
  ///
  /// In tr, this message translates to:
  /// **'AI Diyetisyen Asistanın'**
  String get aiDietitianAssistant;

  /// No description provided for @analyzesMeals.
  ///
  /// In tr, this message translates to:
  /// **'Öğünlerini analiz edip öneriler sunar'**
  String get analyzesMeals;

  /// No description provided for @activityAndRoles.
  ///
  /// In tr, this message translates to:
  /// **'Aktivite ve Roller'**
  String get activityAndRoles;

  /// No description provided for @mostConsumed.
  ///
  /// In tr, this message translates to:
  /// **'En çok tüketilen'**
  String get mostConsumed;

  /// No description provided for @statsLoadError.
  ///
  /// In tr, this message translates to:
  /// **'İstatistikler yüklenemedi'**
  String get statsLoadError;

  /// No description provided for @errorOccurredWithDetails.
  ///
  /// In tr, this message translates to:
  /// **'Üzgünüm, bir hata oluştu. Lütfen tekrar deneyin. Hata: {error}'**
  String errorOccurredWithDetails(String error);

  /// No description provided for @foodName.
  ///
  /// In tr, this message translates to:
  /// **'Yemek Adı'**
  String get foodName;

  /// No description provided for @aiAnalyzing.
  ///
  /// In tr, this message translates to:
  /// **'AI analiz ediyor...'**
  String get aiAnalyzing;

  /// No description provided for @dailyProteinGoal.
  ///
  /// In tr, this message translates to:
  /// **'Günlük Protein Hedefi'**
  String get dailyProteinGoal;

  /// No description provided for @dailyCarbsGoal.
  ///
  /// In tr, this message translates to:
  /// **'Günlük Karbonhidrat Hedefi'**
  String get dailyCarbsGoal;

  /// No description provided for @caloriesKcal.
  ///
  /// In tr, this message translates to:
  /// **'Kalori (kcal)'**
  String get caloriesKcal;

  /// No description provided for @proteinGrams.
  ///
  /// In tr, this message translates to:
  /// **'Protein (gram)'**
  String get proteinGrams;

  /// No description provided for @carbsGrams.
  ///
  /// In tr, this message translates to:
  /// **'Karbonhidrat (gram)'**
  String get carbsGrams;

  /// No description provided for @goalsUpdatedSuccessfully.
  ///
  /// In tr, this message translates to:
  /// **'Hedefler başarıyla güncellendi! 🎯'**
  String get goalsUpdatedSuccessfully;

  /// No description provided for @activityLevelUpdated.
  ///
  /// In tr, this message translates to:
  /// **'Aktivite seviyesi güncellendi! 💪'**
  String get activityLevelUpdated;

  /// No description provided for @dailyGoals.
  ///
  /// In tr, this message translates to:
  /// **'Günlük Hedefler'**
  String get dailyGoals;

  /// No description provided for @watchAdEarnCredits.
  ///
  /// In tr, this message translates to:
  /// **'Reklam İzle, Hak Kazan!'**
  String get watchAdEarnCredits;

  /// No description provided for @earnCreditsPerAd.
  ///
  /// In tr, this message translates to:
  /// **'Her reklam için 2 öğün + 2 soru hakkı kazan'**
  String get earnCreditsPerAd;

  /// No description provided for @currentCredits.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut Haklarınız'**
  String get currentCredits;

  /// No description provided for @mealCredit.
  ///
  /// In tr, this message translates to:
  /// **'Öğün Hakkı'**
  String get mealCredit;

  /// No description provided for @questionCredit.
  ///
  /// In tr, this message translates to:
  /// **'Soru Hakkı'**
  String get questionCredit;

  /// No description provided for @watchAdButton.
  ///
  /// In tr, this message translates to:
  /// **'Reklam İzle'**
  String get watchAdButton;

  /// No description provided for @earnedCredits.
  ///
  /// In tr, this message translates to:
  /// **'🎉 2 öğün + 2 soru hakkı kazandınız!'**
  String get earnedCredits;

  /// No description provided for @cannotWatchAdNow.
  ///
  /// In tr, this message translates to:
  /// **'24 saat geçmeden tekrar reklam izleyemezsiniz. Kalan süre: {hours} saat'**
  String cannotWatchAdNow(int hours);

  /// No description provided for @needLogin.
  ///
  /// In tr, this message translates to:
  /// **'Giriş yapmanız gerekiyor'**
  String get needLogin;

  /// No description provided for @subscriptionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Abonelik'**
  String get subscriptionTitle;

  /// No description provided for @freePlan.
  ///
  /// In tr, this message translates to:
  /// **'Ücretsiz'**
  String get freePlan;

  /// No description provided for @freePlanPrice.
  ///
  /// In tr, this message translates to:
  /// **'0₺'**
  String get freePlanPrice;

  /// No description provided for @freePlanPeriod.
  ///
  /// In tr, this message translates to:
  /// **'Süresiz'**
  String get freePlanPeriod;

  /// No description provided for @freePlanFeatures1.
  ///
  /// In tr, this message translates to:
  /// **'5 öğün ekleme hakkı'**
  String get freePlanFeatures1;

  /// No description provided for @freePlanFeatures2.
  ///
  /// In tr, this message translates to:
  /// **'5 AI asistan sorusu'**
  String get freePlanFeatures2;

  /// No description provided for @freePlanFeatures3.
  ///
  /// In tr, this message translates to:
  /// **'Reklamlar'**
  String get freePlanFeatures3;

  /// No description provided for @premiumPlanPrice.
  ///
  /// In tr, this message translates to:
  /// **'199,99₺'**
  String get premiumPlanPrice;

  /// No description provided for @premiumPlanPeriod.
  ///
  /// In tr, this message translates to:
  /// **'Aylık'**
  String get premiumPlanPeriod;

  /// No description provided for @premiumPlanFeatures1.
  ///
  /// In tr, this message translates to:
  /// **'100 öğün ekleme hakkı'**
  String get premiumPlanFeatures1;

  /// No description provided for @premiumPlanFeatures2.
  ///
  /// In tr, this message translates to:
  /// **'100 AI asistan sorusu'**
  String get premiumPlanFeatures2;

  /// No description provided for @premiumPlanFeatures3.
  ///
  /// In tr, this message translates to:
  /// **'Reklamsız deneyim'**
  String get premiumPlanFeatures3;

  /// No description provided for @premiumPlanFeatures4.
  ///
  /// In tr, this message translates to:
  /// **'Öncelikli destek'**
  String get premiumPlanFeatures4;

  /// No description provided for @premiumPlusPlanPrice.
  ///
  /// In tr, this message translates to:
  /// **'399,99₺'**
  String get premiumPlusPlanPrice;

  /// No description provided for @premiumPlusPlanFeatures1.
  ///
  /// In tr, this message translates to:
  /// **'Sınırsız öğün ekleme'**
  String get premiumPlusPlanFeatures1;

  /// No description provided for @premiumPlusPlanFeatures2.
  ///
  /// In tr, this message translates to:
  /// **'Sınırsız AI asistan sorusu'**
  String get premiumPlusPlanFeatures2;

  /// No description provided for @premiumPlusPlanFeatures3.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Premium özellikler'**
  String get premiumPlusPlanFeatures3;

  /// No description provided for @premiumPlusPlanFeatures4.
  ///
  /// In tr, this message translates to:
  /// **'Gelişmiş istatistikler'**
  String get premiumPlusPlanFeatures4;

  /// No description provided for @premiumPlusPlanFeatures5.
  ///
  /// In tr, this message translates to:
  /// **'Özel AI önerileri'**
  String get premiumPlusPlanFeatures5;

  /// No description provided for @premiumPlusPlanFeatures6.
  ///
  /// In tr, this message translates to:
  /// **'7/24 destek'**
  String get premiumPlusPlanFeatures6;

  /// No description provided for @viewPackages.
  ///
  /// In tr, this message translates to:
  /// **'Paketleri görüntüle'**
  String get viewPackages;

  /// No description provided for @myMessages.
  ///
  /// In tr, this message translates to:
  /// **'Mesajlarım'**
  String get myMessages;

  /// No description provided for @noMessagesYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz mesajınız yok'**
  String get noMessagesYet;

  /// No description provided for @untitled.
  ///
  /// In tr, this message translates to:
  /// **'Başlıksız'**
  String get untitled;

  /// No description provided for @close.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get close;

  /// No description provided for @deleteMessage.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get deleteMessage;

  /// No description provided for @messageDeleteError.
  ///
  /// In tr, this message translates to:
  /// **'Mesaj silinemedi: {error}'**
  String messageDeleteError(String error);

  /// No description provided for @now.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi'**
  String get now;

  /// No description provided for @minutesAgo.
  ///
  /// In tr, this message translates to:
  /// **'{minutes} dakika önce'**
  String minutesAgo(int minutes);

  /// No description provided for @hoursAgo.
  ///
  /// In tr, this message translates to:
  /// **'{hours} saat önce'**
  String hoursAgo(int hours);

  /// No description provided for @yesterday.
  ///
  /// In tr, this message translates to:
  /// **'Dün'**
  String get yesterday;

  /// No description provided for @daysAgo.
  ///
  /// In tr, this message translates to:
  /// **'{days} gün önce'**
  String daysAgo(int days);

  /// No description provided for @adminPanelTitle.
  ///
  /// In tr, this message translates to:
  /// **'Admin Panel'**
  String get adminPanelTitle;

  /// No description provided for @noAccess.
  ///
  /// In tr, this message translates to:
  /// **'Bu sayfaya erişim yetkiniz yok.'**
  String get noAccess;

  /// No description provided for @subscriptionStats.
  ///
  /// In tr, this message translates to:
  /// **'Abonelik İstatistikleri'**
  String get subscriptionStats;

  /// No description provided for @sendBulkMessage.
  ///
  /// In tr, this message translates to:
  /// **'Toplu Mesaj Gönder'**
  String get sendBulkMessage;

  /// No description provided for @createScheduled.
  ///
  /// In tr, this message translates to:
  /// **'Zamanlanmış Mesaj Oluştur'**
  String get createScheduled;

  /// No description provided for @scheduledMessagesList.
  ///
  /// In tr, this message translates to:
  /// **'Zamanlanmış Mesajlar'**
  String get scheduledMessagesList;

  /// No description provided for @deleteConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Bu mesajı silmek istediğinizden emin misiniz?'**
  String get deleteConfirm;

  /// No description provided for @mealAddedSuccessfully.
  ///
  /// In tr, this message translates to:
  /// **'Öğün başarıyla eklendi! 🎉'**
  String get mealAddedSuccessfully;

  /// No description provided for @selectMealOptional.
  ///
  /// In tr, this message translates to:
  /// **'Öğün Seç (Opsiyonel)'**
  String get selectMealOptional;

  /// No description provided for @askAboutMeal.
  ///
  /// In tr, this message translates to:
  /// **'{mealTitle} hakkında sor...'**
  String askAboutMeal(String mealTitle);

  /// No description provided for @askAiAssistant.
  ///
  /// In tr, this message translates to:
  /// **'AI asistanına sor...'**
  String get askAiAssistant;

  /// No description provided for @removeMealSelection.
  ///
  /// In tr, this message translates to:
  /// **'Öğün seçimini kaldır'**
  String get removeMealSelection;

  /// No description provided for @typing.
  ///
  /// In tr, this message translates to:
  /// **'Yazıyor...'**
  String get typing;

  /// No description provided for @photo.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf'**
  String get photo;

  /// No description provided for @description.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama'**
  String get description;

  /// No description provided for @totalCaloriesLabel.
  ///
  /// In tr, this message translates to:
  /// **'Toplam Kalori'**
  String get totalCaloriesLabel;

  /// No description provided for @notificationsOn.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler açık'**
  String get notificationsOn;

  /// No description provided for @notificationsOff.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler kapalı'**
  String get notificationsOff;

  /// No description provided for @appSettings.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama Ayarları'**
  String get appSettings;

  /// No description provided for @invalidEmailAddress.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir e-posta adresi girin'**
  String get invalidEmailAddress;

  /// No description provided for @passwordResetLinkSent.
  ///
  /// In tr, this message translates to:
  /// **'Şifre sıfırlama bağlantısı e-posta adresinize gönderildi.'**
  String get passwordResetLinkSent;

  /// No description provided for @okButton.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get okButton;

  /// No description provided for @sendButton.
  ///
  /// In tr, this message translates to:
  /// **'Gönder'**
  String get sendButton;

  /// No description provided for @cancelButton.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get cancelButton;

  /// No description provided for @anErrorOccurred.
  ///
  /// In tr, this message translates to:
  /// **'Bir hata oluştu'**
  String get anErrorOccurred;

  /// No description provided for @pleaseTryAgain.
  ///
  /// In tr, this message translates to:
  /// **'Bir hata oluştu. Lütfen tekrar deneyin.'**
  String get pleaseTryAgain;

  /// No description provided for @unreadMessage.
  ///
  /// In tr, this message translates to:
  /// **'{count} okunmamış mesaj'**
  String unreadMessage(int count);

  /// No description provided for @adminMessages.
  ///
  /// In tr, this message translates to:
  /// **'Admin mesajları'**
  String get adminMessages;

  /// No description provided for @titleAndPhotoRequired.
  ///
  /// In tr, this message translates to:
  /// **'Başlık ve fotoğraf zorunludur'**
  String get titleAndPhotoRequired;

  /// No description provided for @atLeastOneItemRequired.
  ///
  /// In tr, this message translates to:
  /// **'En az bir öğe eklemelisiniz'**
  String get atLeastOneItemRequired;

  /// No description provided for @managementAndStatistics.
  ///
  /// In tr, this message translates to:
  /// **'Yönetim ve istatistikler'**
  String get managementAndStatistics;

  /// No description provided for @purchaseError.
  ///
  /// In tr, this message translates to:
  /// **'Satın alma hatası: {error}'**
  String purchaseError(String error);

  /// No description provided for @subscriptionActivated.
  ///
  /// In tr, this message translates to:
  /// **'🎉 {type} aboneliğiniz aktif edildi!'**
  String subscriptionActivated(String type);

  /// No description provided for @subscriptionActivationFailed.
  ///
  /// In tr, this message translates to:
  /// **'Abonelik aktif edilemedi: {error}'**
  String subscriptionActivationFailed(String error);

  /// No description provided for @nextAdWaitHours.
  ///
  /// In tr, this message translates to:
  /// **'Bir sonraki reklam için {hours} saat {minutes} dakika beklemelisiniz'**
  String nextAdWaitHours(int hours, int minutes);

  /// No description provided for @nextAdWaitMinutes.
  ///
  /// In tr, this message translates to:
  /// **'Bir sonraki reklam için {minutes} dakika beklemelisiniz'**
  String nextAdWaitMinutes(int minutes);

  /// No description provided for @adLoading.
  ///
  /// In tr, this message translates to:
  /// **'Reklam Yükleniyor...'**
  String get adLoading;

  /// No description provided for @earnUnlimitedCredits.
  ///
  /// In tr, this message translates to:
  /// **'Reklam izleyerek sınırsız hak kazanabilirsiniz!'**
  String get earnUnlimitedCredits;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'fr', 'it', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
