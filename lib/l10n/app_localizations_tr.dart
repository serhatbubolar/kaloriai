// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appName => 'Kaloriai';

  @override
  String get login => 'Giriş Yap';

  @override
  String get register => 'Kayıt Ol';

  @override
  String get email => 'E-posta';

  @override
  String get password => 'Şifre';

  @override
  String get name => 'Ad Soyad';

  @override
  String get forgotPassword => 'Şifremi Unuttum';

  @override
  String get noAccount => 'Hesabın yok mu? Kayıt ol';

  @override
  String get hasAccount => 'Hesabın var mı? Giriş yap';

  @override
  String get continueJourney =>
      'Fitness yolculuğuna kaldığın yerden devam et 🚀';

  @override
  String get trackEnergy => 'Enerjini takip et, hedeflerine ulaş 💪';

  @override
  String get daily => 'Günlük';

  @override
  String get assistant => 'Asistan';

  @override
  String get statistics => 'İstatistikler';

  @override
  String get profile => 'Profil';

  @override
  String get logout => 'Çıkış';

  @override
  String get addMeal => 'Öğün Ekle';

  @override
  String get mealTitle => 'Başlık';

  @override
  String get mealDescription => 'Açıklama (opsiyonel)';

  @override
  String get content => 'İçerik:';

  @override
  String get addNewItem => 'Yeni Öğe Ekle';

  @override
  String get itemName => 'Besin Adı';

  @override
  String get amount => 'Miktar';

  @override
  String get calories => 'Kalori';

  @override
  String get protein => 'Protein';

  @override
  String get carbs => 'Karbonhidrat';

  @override
  String get totalCalories => 'Toplam Kalori';

  @override
  String get totalProtein => 'Toplam Protein';

  @override
  String get totalCarbs => 'Toplam Karbonhidrat';

  @override
  String get save => 'Kaydet';

  @override
  String get cancel => 'İptal';

  @override
  String get delete => 'Sil';

  @override
  String get edit => 'Düzenle';

  @override
  String get weeklySummary => 'Haftalık Özet';

  @override
  String get averageCalories => 'Ortalama Kalori';

  @override
  String get averageProtein => 'Ortalama Protein';

  @override
  String get averageCarbs => 'Ortalama Karbonhidrat';

  @override
  String get subscription => 'Abonelik';

  @override
  String get currentPlan => 'Mevcut Plan';

  @override
  String get free => 'Ücretsiz';

  @override
  String get premium => 'Premium';

  @override
  String get premiumPlus => 'Premium Plus';

  @override
  String get monthly => 'Aylık';

  @override
  String get unlimited => 'Sınırsız';

  @override
  String mealCredits(int count) {
    return '$count öğün ekleme hakkı';
  }

  @override
  String aiQuestionCredits(int count) {
    return '$count AI asistan sorusu';
  }

  @override
  String get ads => 'Reklamlar';

  @override
  String get adFree => 'Reklamsız deneyim';

  @override
  String get prioritySupport => 'Öncelikli destek';

  @override
  String get advancedStats => 'Gelişmiş istatistikler';

  @override
  String get specialAiRecommendations => 'Özel AI önerileri';

  @override
  String get support24_7 => '7/24 destek';

  @override
  String get earnCredits => 'Hak Kazan';

  @override
  String get watchAd => 'Reklam İzle';

  @override
  String get watchAdToEarn => 'Reklam izleyerek hak kazan';

  @override
  String get earnMealCredit => 'Öğün ekleme hakkı kazan';

  @override
  String get earnAiCredit => 'AI sorusu hakkı kazan';

  @override
  String canWatchIn(int hours, int minutes) {
    return 'Şu anda reklam izleyemezsiniz. $hours saat $minutes dakika sonra tekrar deneyin.';
  }

  @override
  String get settings => 'Ayarlar';

  @override
  String get dailyCalorieGoal => 'Günlük Kalori Hedefi';

  @override
  String get activityLevel => 'Aktivite Seviyesi';

  @override
  String get language => 'Dil';

  @override
  String get selectLanguage => 'Dil Seç';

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
  String get messages => 'Mesajlar';

  @override
  String get noMessages => 'Henüz mesaj yok';

  @override
  String get adminPanel => 'Admin Paneli';

  @override
  String get users => 'Kullanıcılar';

  @override
  String get totalUsers => 'Toplam Kullanıcı';

  @override
  String get activeUsers => 'Aktif Kullanıcı';

  @override
  String get sendMessage => 'Mesaj Gönder';

  @override
  String get bulkMessage => 'Toplu Mesaj';

  @override
  String get scheduledMessage => 'Zamanlanmış Mesaj';

  @override
  String get messageTitle => 'Mesaj Başlığı';

  @override
  String get messageBody => 'Mesaj İçeriği';

  @override
  String get selectDateTime => 'Tarih ve Saat Seç';

  @override
  String get createScheduledMessage => 'Zamanlanmış Mesaj Oluştur';

  @override
  String get scheduledMessages => 'Zamanlanmış Mesajlar';

  @override
  String get noScheduledMessages => 'Henüz zamanlanmış mesaj yok';

  @override
  String get pending => 'Bekliyor';

  @override
  String get sent => 'Gönderildi';

  @override
  String get cancelled => 'İptal Edildi';

  @override
  String get cancelMessage => 'İptal Et';

  @override
  String get aiAssistant => 'AI Asistan';

  @override
  String get typeMessage => 'Mesajınızı yazın...';

  @override
  String get send => 'Gönder';

  @override
  String get noCredits => 'AI sorusu hakkınız kalmadı';

  @override
  String get error => 'Hata';

  @override
  String get success => 'Başarılı';

  @override
  String get loading => 'Yükleniyor...';

  @override
  String get required => 'Zorunlu';

  @override
  String get invalidEmail => 'Geçerli bir e-posta girin';

  @override
  String get passwordTooShort => 'En az 6 karakter girin';

  @override
  String get nameRequired => 'Ad zorunlu';

  @override
  String get todayMeals => 'Bugünkü Öğünlerin';

  @override
  String get noMealsToday => 'Henüz bugün için öğün eklenmemiş';

  @override
  String get addFirstMeal => 'İlk öğününü ekle ve başla!';

  @override
  String get forgotPasswordTitle => 'Şifremi Unuttum';

  @override
  String get forgotPasswordMessage =>
      'E-posta adresinize şifre sıfırlama bağlantısı göndereceğiz.';

  @override
  String get sendResetLink => 'Sıfırlama Bağlantısı Gönder';

  @override
  String get resetLinkSent => 'Sıfırlama bağlantısı gönderildi';

  @override
  String get checkEmail => 'E-postanızı kontrol edin';

  @override
  String get about => 'Hakkında';

  @override
  String get appVersion => 'Uygulama versiyonu ve bilgileri';

  @override
  String get appInfo => 'Kalori takip uygulaması\nVersiyon: 1.0.0';

  @override
  String get ok => 'Tamam';

  @override
  String get notifications => 'Bildirimler';

  @override
  String get notificationReminders => 'Öğün hatırlatmaları ve günlük özetler';

  @override
  String get notificationsEnabled => 'Bildirimler açıldı 🔔';

  @override
  String get notificationsDisabled => 'Bildirimler kapatıldı 🔕';

  @override
  String get size => 'Boyut';

  @override
  String get small => 'Küçük';

  @override
  String get medium => 'Orta';

  @override
  String get large => 'Büyük';

  @override
  String get selectPhoto => 'Fotoğraf Seç';

  @override
  String get camera => 'Kamera';

  @override
  String get gallery => 'Galeri';

  @override
  String get removePhoto => 'Fotoğrafı Kaldır';

  @override
  String get mealSaved => 'Öğün kaydedildi';

  @override
  String get mealDeleted => 'Öğün silindi';

  @override
  String get deleteMeal => 'Öğünü Sil';

  @override
  String get deleteMealConfirm =>
      'Bu öğünü silmek istediğinizden emin misiniz?';

  @override
  String get yes => 'Evet';

  @override
  String get no => 'Hayır';

  @override
  String get anonymousUser => 'İsimsiz Sporcu';

  @override
  String get subscriptionPackages => 'Abonelik Paketleri';

  @override
  String get perMonth => '/ay';

  @override
  String get purchase => 'Satın Al';

  @override
  String get current => 'Mevcut';

  @override
  String get earnCreditsDescription =>
      'Reklam izleyerek öğün ekleme veya AI sorusu hakkı kazanabilirsiniz';

  @override
  String get noCreditsMessage =>
      'AI soru hakkınız kalmadı. Hak kazan sayfasından reklam izleyerek hak kazanabilirsiniz.';

  @override
  String get aiGreeting =>
      'Merhaba! Öğünlerini birlikte analiz edelim. Bugün nasıl hissediyorsun?';

  @override
  String get selectMeal => 'Öğün Seç';

  @override
  String get selectMealToAsk => 'Hakkında soru sormak istediğin öğünü seç';

  @override
  String get noMealsToSelect => 'Henüz öğün yok';

  @override
  String errorOccurred(String error) {
    return 'Hata: $error';
  }

  @override
  String get aboutMeal => 'Bu öğün hakkında soruyorum';

  @override
  String get aiDietitianAssistant => 'AI Diyetisyen Asistanın';

  @override
  String get analyzesMeals => 'Öğünlerini analiz edip öneriler sunar';

  @override
  String get activityAndRoles => 'Aktivite ve Roller';

  @override
  String get mostConsumed => 'En çok tüketilen';

  @override
  String get statsLoadError => 'İstatistikler yüklenemedi';

  @override
  String errorOccurredWithDetails(String error) {
    return 'Üzgünüm, bir hata oluştu. Lütfen tekrar deneyin. Hata: $error';
  }

  @override
  String get foodName => 'Yemek Adı';

  @override
  String get aiAnalyzing => 'AI analiz ediyor...';

  @override
  String get dailyProteinGoal => 'Günlük Protein Hedefi';

  @override
  String get dailyCarbsGoal => 'Günlük Karbonhidrat Hedefi';

  @override
  String get caloriesKcal => 'Kalori (kcal)';

  @override
  String get proteinGrams => 'Protein (gram)';

  @override
  String get carbsGrams => 'Karbonhidrat (gram)';

  @override
  String get goalsUpdatedSuccessfully => 'Hedefler başarıyla güncellendi! 🎯';

  @override
  String get activityLevelUpdated => 'Aktivite seviyesi güncellendi! 💪';

  @override
  String get dailyGoals => 'Günlük Hedefler';

  @override
  String get watchAdEarnCredits => 'Reklam İzle, Hak Kazan!';

  @override
  String get earnCreditsPerAd => 'Her reklam için 2 öğün + 2 soru hakkı kazan';

  @override
  String get currentCredits => 'Mevcut Haklarınız';

  @override
  String get mealCredit => 'Öğün Hakkı';

  @override
  String get questionCredit => 'Soru Hakkı';

  @override
  String get watchAdButton => 'Reklam İzle';

  @override
  String get earnedCredits => '🎉 2 öğün + 2 soru hakkı kazandınız!';

  @override
  String cannotWatchAdNow(int hours) {
    return '24 saat geçmeden tekrar reklam izleyemezsiniz. Kalan süre: $hours saat';
  }

  @override
  String get needLogin => 'Giriş yapmanız gerekiyor';

  @override
  String get subscriptionTitle => 'Abonelik';

  @override
  String get freePlan => 'Ücretsiz';

  @override
  String get freePlanPrice => '0₺';

  @override
  String get freePlanPeriod => 'Süresiz';

  @override
  String get freePlanFeatures1 => '5 öğün ekleme hakkı';

  @override
  String get freePlanFeatures2 => '5 AI asistan sorusu';

  @override
  String get freePlanFeatures3 => 'Reklamlar';

  @override
  String get premiumPlanPrice => '199,99₺';

  @override
  String get premiumPlanPeriod => 'Aylık';

  @override
  String get premiumPlanFeatures1 => '100 öğün ekleme hakkı';

  @override
  String get premiumPlanFeatures2 => '100 AI asistan sorusu';

  @override
  String get premiumPlanFeatures3 => 'Reklamsız deneyim';

  @override
  String get premiumPlanFeatures4 => 'Öncelikli destek';

  @override
  String get premiumPlusPlanPrice => '399,99₺';

  @override
  String get premiumPlusPlanFeatures1 => 'Sınırsız öğün ekleme';

  @override
  String get premiumPlusPlanFeatures2 => 'Sınırsız AI asistan sorusu';

  @override
  String get premiumPlusPlanFeatures3 => 'Tüm Premium özellikler';

  @override
  String get premiumPlusPlanFeatures4 => 'Gelişmiş istatistikler';

  @override
  String get premiumPlusPlanFeatures5 => 'Özel AI önerileri';

  @override
  String get premiumPlusPlanFeatures6 => '7/24 destek';

  @override
  String get viewPackages => 'Paketleri görüntüle';

  @override
  String get myMessages => 'Mesajlarım';

  @override
  String get noMessagesYet => 'Henüz mesajınız yok';

  @override
  String get untitled => 'Başlıksız';

  @override
  String get close => 'Kapat';

  @override
  String get deleteMessage => 'Sil';

  @override
  String messageDeleteError(String error) {
    return 'Mesaj silinemedi: $error';
  }

  @override
  String get now => 'Şimdi';

  @override
  String minutesAgo(int minutes) {
    return '$minutes dakika önce';
  }

  @override
  String hoursAgo(int hours) {
    return '$hours saat önce';
  }

  @override
  String get yesterday => 'Dün';

  @override
  String daysAgo(int days) {
    return '$days gün önce';
  }

  @override
  String get adminPanelTitle => 'Admin Panel';

  @override
  String get noAccess => 'Bu sayfaya erişim yetkiniz yok.';

  @override
  String get subscriptionStats => 'Abonelik İstatistikleri';

  @override
  String get sendBulkMessage => 'Toplu Mesaj Gönder';

  @override
  String get createScheduled => 'Zamanlanmış Mesaj Oluştur';

  @override
  String get scheduledMessagesList => 'Zamanlanmış Mesajlar';

  @override
  String get deleteConfirm => 'Bu mesajı silmek istediğinizden emin misiniz?';

  @override
  String get mealAddedSuccessfully => 'Öğün başarıyla eklendi! 🎉';

  @override
  String get selectMealOptional => 'Öğün Seç (Opsiyonel)';

  @override
  String askAboutMeal(String mealTitle) {
    return '$mealTitle hakkında sor...';
  }

  @override
  String get askAiAssistant => 'AI asistanına sor...';

  @override
  String get removeMealSelection => 'Öğün seçimini kaldır';

  @override
  String get typing => 'Yazıyor...';

  @override
  String get photo => 'Fotoğraf';

  @override
  String get description => 'Açıklama';

  @override
  String get totalCaloriesLabel => 'Toplam Kalori';

  @override
  String get notificationsOn => 'Bildirimler açık';

  @override
  String get notificationsOff => 'Bildirimler kapalı';

  @override
  String get appSettings => 'Uygulama Ayarları';

  @override
  String get invalidEmailAddress => 'Geçerli bir e-posta adresi girin';

  @override
  String get passwordResetLinkSent =>
      'Şifre sıfırlama bağlantısı e-posta adresinize gönderildi.';

  @override
  String get okButton => 'Tamam';

  @override
  String get sendButton => 'Gönder';

  @override
  String get cancelButton => 'İptal';

  @override
  String get anErrorOccurred => 'Bir hata oluştu';

  @override
  String get pleaseTryAgain => 'Bir hata oluştu. Lütfen tekrar deneyin.';

  @override
  String unreadMessage(int count) {
    return '$count okunmamış mesaj';
  }

  @override
  String get adminMessages => 'Admin mesajları';

  @override
  String get titleAndPhotoRequired => 'Başlık ve fotoğraf zorunludur';

  @override
  String get atLeastOneItemRequired => 'En az bir öğe eklemelisiniz';

  @override
  String get managementAndStatistics => 'Yönetim ve istatistikler';

  @override
  String purchaseError(String error) {
    return 'Satın alma hatası: $error';
  }

  @override
  String subscriptionActivated(String type) {
    return '🎉 $type aboneliğiniz aktif edildi!';
  }

  @override
  String subscriptionActivationFailed(String error) {
    return 'Abonelik aktif edilemedi: $error';
  }

  @override
  String nextAdWaitHours(int hours, int minutes) {
    return 'Bir sonraki reklam için $hours saat $minutes dakika beklemelisiniz';
  }

  @override
  String nextAdWaitMinutes(int minutes) {
    return 'Bir sonraki reklam için $minutes dakika beklemelisiniz';
  }

  @override
  String get adLoading => 'Reklam Yükleniyor...';

  @override
  String get earnUnlimitedCredits =>
      'Reklam izleyerek sınırsız hak kazanabilirsiniz!';
}
