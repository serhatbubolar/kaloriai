# Kaloriai - Uygulama Özellikleri ve Detayları

## 📱 Genel Bakış

**Kaloriai**, kullanıcıların günlük kalori takibini yapmalarını, beslenme alışkanlıklarını analiz etmelerini ve AI destekli beslenme önerileri almalarını sağlayan kapsamlı bir mobil sağlık uygulamasıdır.

**Versiyon**: 1.0.0+1  
**Platform**: iOS & Android (Flutter)  
**Backend**: Firebase (Firestore, Authentication, Storage, Cloud Functions)

---

## 🎯 Ana Özellikler

### 1. 🔐 Kimlik Doğrulama ve Kullanıcı Yönetimi

#### Giriş/Kayıt Sistemi
- ✅ **E-posta ve Şifre ile Giriş**
- ✅ **Yeni Kullanıcı Kaydı**
- ✅ **Şifre Sıfırlama** (E-posta ile)
- ✅ **Otomatik Oturum Yönetimi**
- ✅ **Güvenli Firebase Authentication**

#### Kullanıcı Profili
- ✅ Kullanıcı adı ve e-posta gösterimi
- ✅ Profil avatarı (baş harf ile)
- ✅ Kullanıcı ayarları yönetimi
- ✅ Aktivite seviyesi ayarları
- ✅ Günlük kalori hedefi belirleme

---

### 2. 🍽️ Öğün Takibi (Meal Log)

#### Öğün Ekleme
- ✅ **Fotoğraflı öğün ekleme** (Kamera veya galeri)
- ✅ **Öğün başlığı ve açıklaması**
- ✅ **Çoklu besin öğesi ekleme**
  - Besin adı
  - Miktar ve porsiyon bilgisi
  - Kalori, protein, karbonhidrat bilgileri
- ✅ **Otomatik toplam hesaplama**
  - Toplam kalori
  - Toplam protein
  - Toplam karbonhidrat
- ✅ **Firebase Storage ile fotoğraf yükleme**

#### Öğün Görüntüleme
- ✅ **Günlük öğün listesi** (tarih bazında)
- ✅ **Öğün kartları** (görsel ve detaylı)
- ✅ **Öğün detay görüntüleme**
- ✅ **Toplam kalori gösterimi** (günlük)
- ✅ **Tarih navigasyonu** (önceki/sonraki gün)

#### Öğün Yönetimi
- ✅ Öğün silme
- ✅ Öğün düzenleme (gelecekte)
- ✅ Fotoğraf görüntüleme

---

### 3. 🤖 AI Asistan

#### AI Özellikleri
- ✅ **Chatbot arayüzü**
- ✅ **OpenAI entegrasyonu** (GPT modeli)
- ✅ **Beslenme önerileri**
- ✅ **Öğün analizi**
- ✅ **Kişiselleştirilmiş tavsiyeler**
- ✅ **Kullanıcı öğünlerini analiz etme**

#### Mesajlaşma
- ✅ Gerçek zamanlı sohbet
- ✅ Mesaj geçmişi
- ✅ Kullanıcı ve asistan mesajları ayrımı
- ✅ Mesaj gönderme ve alma

#### Kredi Sistemi
- ✅ **Günlük soru hakkı** (abonelik planına göre)
- ✅ Kredi kontrolü
- ✅ Kredi tüketimi

---

### 4. 📊 İstatistikler ve Analiz

#### Haftalık Özet
- ✅ **Haftalık kalori ortalaması**
- ✅ **Haftalık protein ortalaması**
- ✅ **Haftalık karbonhidrat ortalaması**
- ✅ **Grafik gösterimleri**
- ✅ **Günlük karşılaştırmalar**

#### İstatistik Metrikleri
- ✅ Toplam öğün sayısı
- ✅ Ortalama kalori
- ✅ Ortalama protein
- ✅ Ortalama karbonhidrat
- ✅ Trend analizi

#### Görselleştirme
- ✅ Grafikler ve çizelgeler
- ✅ Renkli gösterimler
- ✅ İnteraktif veri görüntüleme

---

### 5. 💎 Abonelik Sistemi

#### Abonelik Planları

**🆓 Ücretsiz Plan**
- 5 öğün ekleme hakkı (günlük)
- 5 AI asistan sorusu (günlük)
- Temel özellikler
- Reklamlı deneyim

**💎 Premium Plan (199,99₺/ay)**
- 100 öğün ekleme hakkı (aylık)
- 100 AI asistan sorusu (aylık)
- Reklamsız deneyim
- Öncelikli destek
- Gelişmiş istatistikler

**⭐ Premium Plus Plan (399,99₺/ay)**
- Sınırsız öğün ekleme
- Sınırsız AI asistan sorusu
- Tüm Premium özellikler
- Gelişmiş istatistikler ve raporlar
- Özel AI önerileri
- 7/24 öncelikli destek

#### Abonelik Yönetimi
- ✅ Abonelik satın alma (In-App Purchase)
- ✅ Abonelik durumu kontrolü
- ✅ Abonelik iptal etme
- ✅ Abonelik yenileme
- ✅ Kredi yönetimi

#### Hak Kazanma Sistemi
- ✅ **Reklam izleyerek hak kazanma**
  - Öğün ekleme hakkı kazanma
  - AI sorusu hakkı kazanma
- ✅ **Cooldown sistemi** (saatlik limit)
- ✅ Kalan süre gösterimi
- ✅ AdMob entegrasyonu

---

### 6. 📢 Bildirim Sistemi

#### Bildirim Türleri
- ✅ **Push bildirimleri** (Firebase Cloud Messaging)
- ✅ **Yerel bildirimler** (Flutter Local Notifications)
- ✅ **Admin mesajları**
- ✅ **Zamanlanmış bildirimler**

#### Bildirim Özellikleri
- ✅ Gerçek zamanlı bildirimler
- ✅ Bildirim geçmişi
- ✅ Bildirim okundu/okunmadı durumu
- ✅ Bildirim tıklama yönetimi
- ✅ Duplicate kontrolü

---

### 7. 👨‍💼 Admin Paneli

#### Admin Özellikleri
- ✅ **Kullanıcı yönetimi**
  - Toplam kullanıcı sayısı
  - Aktif kullanıcı sayısı
  - Kullanıcı listesi
  - Kullanıcı detayları
- ✅ **İstatistikler**
  - Abonelik istatistikleri
  - Son 7 gün içinde kayıt olan kullanıcılar
- ✅ **Mesajlaşma**
  - Toplu mesaj gönderme
  - Zamanlanmış mesaj gönderme
  - Mesaj geçmişi
  - Zamanlanmış mesaj yönetimi
- ✅ **Bildirim yönetimi**
  - Bildirim gönderme
  - Bildirim geçmişi

#### Admin Mesajlaşma
- ✅ **Toplu Mesaj Gönderme**
  - Tüm kullanıcılara anında mesaj
  - Otomatik dağıtım (Cloud Functions)
- ✅ **Zamanlanmış Mesaj Gönderme**
  - Tarih ve saat seçimi
  - İstanbul saati desteği
  - Otomatik gönderim (Cloud Functions)
  - Mesaj listesi ve silme

---

### 8. 💬 Mesajlaşma Sistemi

#### Kullanıcı Mesajları
- ✅ Admin mesajlarını görüntüleme
- ✅ Mesaj okundu/okunmadı durumu
- ✅ Mesaj geçmişi
- ✅ Bildirim ile mesaj alma

---

### 9. 📱 Kullanıcı Ayarları

#### Ayarlar Sayfası
- ✅ **Günlük Kalori Hedefi**
  - Özelleştirilebilir hedef
  - Kaydetme ve güncelleme
- ✅ **Aktivite Seviyesi**
  - Hareketsiz
  - Az aktif
  - Orta aktif
  - Çok aktif
  - Aşırı aktif
- ✅ **Uygulama Ayarları**
  - Bildirim ayarları
  - Dil ayarları (gelecekte)
  - Tema ayarları (gelecekte)

---

### 10. 📸 Fotoğraf Yönetimi

#### Fotoğraf Özellikleri
- ✅ **Kamera entegrasyonu** (image_picker)
- ✅ **Galeri seçimi**
- ✅ **Firebase Storage yükleme**
- ✅ **Fotoğraf görüntüleme**
- ✅ **Fotoğraf silme**

---

### 11. 💰 Monetizasyon

#### Reklam Sistemi
- ✅ **AdMob entegrasyonu**
- ✅ **Banner reklamlar**
- ✅ **Interstitial reklamlar** (tam ekran)
- ✅ **Reklam gösterim kontrolü** (Premium kullanıcılar için kapalı)
- ✅ **Reklam izleyerek hak kazanma**

#### In-App Purchase
- ✅ **Google Play Store entegrasyonu**
- ✅ **App Store entegrasyonu** (iOS)
- ✅ **Abonelik satın alma**
- ✅ **Abonelik durumu kontrolü**
- ✅ **Abonelik yenileme**

---

## 🏗️ Teknik Mimari

### Frontend (Flutter)

#### State Management
- ✅ **Riverpod** (State management)
- ✅ Provider pattern
- ✅ StateNotifier kullanımı

#### Navigation
- ✅ **GoRouter** (Routing)
- ✅ Bottom navigation bar
- ✅ Sayfa geçişleri

#### UI/UX
- ✅ Material Design 3
- ✅ Dark theme
- ✅ Gradient tasarımlar
- ✅ Animasyonlar
- ✅ Responsive tasarım

### Backend (Firebase)

#### Firebase Servisleri
- ✅ **Firebase Authentication**
  - E-posta/şifre authentication
  - Kullanıcı yönetimi
- ✅ **Cloud Firestore**
  - Kullanıcı veritabanı
  - Öğün veritabanı
  - Mesaj veritabanı
  - Admin veritabanı
- ✅ **Firebase Storage**
  - Fotoğraf depolama
  - Dosya yükleme/indirme
- ✅ **Firebase Cloud Messaging**
  - Push bildirimleri
  - Bildirim yönetimi
- ✅ **Firebase Cloud Functions**
  - Toplu mesaj gönderme
  - Zamanlanmış mesaj kontrolü
  - Otomatik işlemler

#### Cloud Functions
- ✅ **sendBulkMessage**: Toplu mesaj gönderme
- ✅ **checkScheduledMessages**: Zamanlanmış mesaj kontrolü (her 1 dakikada bir)
- ✅ Otomatik mesaj dağıtımı
- ✅ Batch işlemler (500'lük gruplar)

---

## 📂 Dosya Yapısı

### Ana Klasörler

```
lib/
├── core/
│   └── services/
│       ├── ad_service.dart              # AdMob reklam servisi
│       ├── admin_service.dart          # Admin panel servisi
│       ├── iap_service.dart            # In-App Purchase servisi
│       ├── message_notification_service.dart  # Bildirim servisi
│       ├── openai_service.dart         # OpenAI AI servisi
│       ├── storage_service.dart        # Firebase Storage servisi
│       ├── subscription_service.dart   # Abonelik servisi
│       └── user_service.dart           # Kullanıcı servisi
│
├── features/
│   ├── admin/
│   │   └── presentation/
│   │       └── admin_panel_page.dart   # Admin panel sayfası
│   │
│   ├── ai_assistant/
│   │   └── presentation/
│   │       └── ai_assistant_page.dart  # AI asistan sayfası
│   │
│   ├── auth/
│   │   └── presentation/
│   │       ├── auth_gate.dart          # Auth kontrolü
│   │       └── auth_screen.dart       # Giriş/kayıt sayfası
│   │
│   ├── home/
│   │   └── presentation/
│   │       └── home_shell.dart         # Ana sayfa shell
│   │
│   ├── meal_log/
│   │   ├── controllers/
│   │   │   └── meal_log_controller.dart
│   │   ├── models/
│   │   │   └── meal_entry.dart
│   │   └── presentation/
│   │       ├── add_meal_dialog.dart
│   │       ├── daily_log_page.dart
│   │       ├── meal_detail_dialog.dart
│   │       └── widgets/
│   │           └── meal_card.dart
│   │
│   ├── messages/
│   │   └── presentation/
│   │       └── messages_page.dart      # Mesajlar sayfası
│   │
│   ├── profile/
│   │   ├── controllers/
│   │   │   └── profile_controller.dart
│   │   ├── models/
│   │   │   └── user_settings.dart
│   │   └── presentation/
│   │       ├── profile_page.dart
│   │       └── settings/
│   │           ├── activity_level_settings_page.dart
│   │           ├── app_settings_page.dart
│   │           └── calorie_goal_settings_page.dart
│   │
│   ├── stats/
│   │   ├── controllers/
│   │   │   └── statistics_controller.dart
│   │   └── presentation/
│   │       └── statistics_page.dart   # İstatistikler sayfası
│   │
│   └── subscription/
│       ├── models/
│       │   └── subscription_model.dart
│       └── presentation/
│           ├── earn_credits_page.dart   # Hak kazan sayfası
│           └── subscription_page.dart  # Abonelik sayfası
│
└── main.dart                            # Ana uygulama dosyası

functions/
└── index.js                             # Cloud Functions
```

---

## 🗄️ Veritabanı Yapısı (Firestore)

### Collections

#### `users/{userId}`
```json
{
  "email": "kullanici@example.com",
  "displayName": "Kullanıcı Adı",
  "role": "user" | "admin",
  "isAdmin": false,
  "subscription": {
    "type": "free" | "premium" | "premiumPlus",
    "startDate": Timestamp,
    "endDate": Timestamp | null,
    "isActive": true
  },
  "credits": {
    "mealCredits": 5,
    "aiQuestionCredits": 5,
    "lastAdWatched": Timestamp | null
  },
  "settings": {
    "dailyCalorieGoal": 2000,
    "activityLevel": "moderate",
    "createdAt": Timestamp,
    "updatedAt": Timestamp
  },
  "createdAt": Timestamp,
  "updatedAt": Timestamp
}
```

#### `users/{userId}/meals/{mealId}`
```json
{
  "title": "Öğle Yemeği",
  "description": "Açıklama",
  "timestamp": Timestamp,
  "items": [
    {
      "name": "Tavuk",
      "amount": "200g",
      "size": "orta",
      "calories": 300,
      "protein": 50,
      "carbs": 0
    }
  ],
  "totalCalories": 300,
  "totalProtein": 50,
  "totalCarbs": 0,
  "photoUrl": "https://...",
  "createdAt": Timestamp
}
```

#### `users/{userId}/messages/{messageId}`
```json
{
  "title": "Bildirim Başlığı",
  "body": "Bildirim içeriği",
  "type": "bulk" | "scheduled",
  "read": false,
  "createdAt": Timestamp
}
```

#### `admin_messages/{messageId}`
```json
{
  "title": "Mesaj başlığı",
  "body": "Mesaj içeriği",
  "type": "bulk",
  "sent": true,
  "totalSent": 1000,
  "createdAt": Timestamp
}
```

#### `scheduled_messages/{messageId}`
```json
{
  "title": "Mesaj başlığı",
  "body": "Mesaj içeriği",
  "scheduledTime": Timestamp,
  "status": "pending" | "sending" | "sent" | "cancelled" | "error",
  "createdAt": Timestamp,
  "sentAt": Timestamp | null,
  "processingStartedAt": Timestamp | null
}
```

#### `notifications/{notificationId}`
```json
{
  "title": "Bildirim başlığı",
  "body": "Bildirim içeriği",
  "userId": "kullanıcı_id" | null,
  "data": {},
  "sent": false,
  "createdAt": Timestamp
}
```

---

## 🔧 Kullanılan Teknolojiler ve Paketler

### Flutter Paketleri

#### Firebase
- `firebase_core: ^3.15.2` - Firebase temel
- `firebase_auth: ^5.7.0` - Kimlik doğrulama
- `cloud_firestore: ^5.6.12` - Veritabanı
- `firebase_storage: ^12.2.0` - Dosya depolama
- `firebase_messaging: ^15.1.3` - Push bildirimleri

#### State Management & Navigation
- `flutter_riverpod: ^2.5.1` - State management
- `go_router: ^14.2.7` - Routing

#### Bildirimler
- `flutter_local_notifications: ^17.2.3` - Yerel bildirimler

#### Medya
- `image_picker: ^1.1.2` - Kamera ve galeri erişimi

#### Reklam ve Satın Alma
- `google_mobile_ads: ^5.1.0` - AdMob reklamlar
- `in_app_purchase: ^3.1.11` - In-App Purchase

#### Yardımcı Paketler
- `intl: ^0.19.0` - Tarih/saat formatlama
- `uuid: ^4.5.1` - Benzersiz ID oluşturma
- `http: ^1.6.0` - HTTP istekleri
- `flutter_dotenv: ^5.1.0` - Ortam değişkenleri

---

## 📱 Ekranlar ve Sayfalar

### Ana Ekranlar

1. **Auth Screen** (`auth_screen.dart`)
   - Giriş yap
   - Kayıt ol
   - Şifremi unuttum

2. **Home Shell** (`home_shell.dart`)
   - Bottom navigation bar
   - 4 ana sekme

3. **Daily Log Page** (`daily_log_page.dart`)
   - Günlük öğün listesi
   - Öğün ekleme butonu
   - Toplam kalori gösterimi

4. **AI Assistant Page** (`ai_assistant_page.dart`)
   - Chat arayüzü
   - Mesaj gönderme
   - AI yanıtları

5. **Statistics Page** (`statistics_page.dart`)
   - Haftalık özet
   - Grafikler
   - İstatistikler

6. **Profile Page** (`profile_page.dart`)
   - Kullanıcı profili
   - Ayarlar
   - Abonelik yönetimi

### Alt Sayfalar

7. **Add Meal Dialog** (`add_meal_dialog.dart`)
   - Öğün ekleme formu
   - Fotoğraf seçimi
   - Besin öğesi ekleme

8. **Meal Detail Dialog** (`meal_detail_dialog.dart`)
   - Öğün detayları
   - Fotoğraf görüntüleme
   - Silme işlemi

9. **Subscription Page** (`subscription_page.dart`)
   - Abonelik planları
   - Satın alma işlemleri

10. **Earn Credits Page** (`earn_credits_page.dart`)
    - Reklam izleme
    - Hak kazanma

11. **Messages Page** (`messages_page.dart`)
    - Admin mesajları
    - Mesaj geçmişi

12. **Admin Panel Page** (`admin_panel_page.dart`)
    - Kullanıcı yönetimi
    - Mesaj gönderme
    - İstatistikler

### Ayarlar Sayfaları

13. **Calorie Goal Settings** (`calorie_goal_settings_page.dart`)
    - Günlük kalori hedefi ayarlama

14. **Activity Level Settings** (`activity_level_settings_page.dart`)
    - Aktivite seviyesi seçimi

15. **App Settings** (`app_settings_page.dart`)
    - Uygulama ayarları

---

## 🎨 Tasarım ve UI Özellikleri

### Renk Paleti
- **Ana Renkler**:
  - Mavi: `#6B9CFF`
  - Turkuaz: `#00C6AE`
  - Kırmızı: `#FF6B6B`
  - Turuncu: `#FF8E53`

- **Arka Plan**:
  - Koyu: `#0D1117`, `#1A1F2E`, `#0A0E1A`
  - Kart: `#1E2530`, `#2A3441`

### Tasarım Özellikleri
- ✅ Dark theme
- ✅ Gradient arka planlar
- ✅ Glassmorphism efektleri
- ✅ Gölge efektleri
- ✅ Animasyonlar
- ✅ Modern kart tasarımları
- ✅ İkon kullanımı

---

## 🔔 Bildirim Sistemi Detayları

### Bildirim Türleri

1. **Push Bildirimleri** (FCM)
   - Firebase Cloud Messaging
   - Uygulama kapalıyken bile çalışır
   - Admin tarafından gönderilir

2. **Yerel Bildirimler**
   - Flutter Local Notifications
   - Uygulama açıkken gösterilir
   - Mesaj bildirimleri

3. **Zamanlanmış Bildirimler**
   - Cloud Functions ile otomatik gönderim
   - Dakika bazında kontrol
   - İstanbul saati desteği

### Bildirim Kanalı
- **Android**: `kaloriai_messages`
- **iOS**: Darwin bildirim ayarları
- Yüksek öncelik
- Ses ve titreşim desteği

---

## 💳 Ödeme ve Abonelik

### In-App Purchase Entegrasyonu

#### Google Play Store
- Premium Monthly: `premium_monthly` (199,99₺)
- Premium Plus Monthly: `premium_plus_monthly` (399,99₺)

#### App Store (iOS)
- Aynı product ID'ler
- App Store Connect'te yapılandırılmalı

### Abonelik Akışı
1. Kullanıcı abonelik sayfasına gider
2. Plan seçer
3. In-App Purchase ile satın alır
4. Firebase'de abonelik durumu güncellenir
5. Kullanıcıya haklar verilir

---

## 📊 İstatistikler ve Metrikler

### Takip Edilen Metrikler
- ✅ Günlük kalori
- ✅ Günlük protein
- ✅ Günlük karbonhidrat
- ✅ Haftalık ortalamalar
- ✅ Toplam öğün sayısı
- ✅ Trend analizi

### Grafikler
- ✅ Haftalık kalori grafiği
- ✅ Haftalık protein grafiği
- ✅ Haftalık karbonhidrat grafiği
- ✅ Günlük karşılaştırmalar

---

## 🛠️ Servisler ve API'ler

### Core Servisler

1. **UserService**
   - Kullanıcı oluşturma/güncelleme
   - Kullanıcı bilgilerini getirme
   - Kullanıcı varlık kontrolü

2. **SubscriptionService**
   - Abonelik yönetimi
   - Kredi yönetimi
   - Hak kontrolü
   - Reklam izleme kontrolü

3. **StorageService**
   - Fotoğraf yükleme
   - Fotoğraf silme
   - Firebase Storage entegrasyonu

4. **AdService**
   - AdMob reklam yönetimi
   - Banner reklamlar
   - Interstitial reklamlar
   - Reklam yükleme/gösterme

5. **IAPService**
   - In-App Purchase yönetimi
   - Satın alma işlemleri
   - Abonelik durumu kontrolü

6. **OpenAIService**
   - AI asistan entegrasyonu
   - Mesaj gönderme
   - Yanıt alma

7. **AdminService**
   - Admin panel işlemleri
   - Kullanıcı yönetimi
   - Mesaj gönderme
   - İstatistikler

8. **MessageNotificationService**
   - Bildirim yönetimi
   - Mesaj dinleme
   - Bildirim gösterme

---

## 🔐 Güvenlik

### Güvenlik Özellikleri
- ✅ Firebase Authentication ile güvenli giriş
- ✅ Firestore güvenlik kuralları
- ✅ Kullanıcı bazlı veri erişimi
- ✅ Admin yetki kontrolü
- ✅ Şifre sıfırlama güvenliği

---

## 📈 Performans ve Optimizasyon

### Optimizasyonlar
- ✅ Batch işlemler (500'lük gruplar)
- ✅ Lazy loading
- ✅ Image caching
- ✅ Stream kullanımı (gerçek zamanlı güncellemeler)
- ✅ Duplicate kontrolü

---

## 🌐 Desteklenen Platformlar

- ✅ **Android** (minimum SDK 21)
- ✅ **iOS** (minimum iOS 12)
- ✅ **Türkçe dil desteği**

---

## 📝 Notlar ve Sınırlamalar

### Mevcut Sınırlamalar
- Ücretsiz plan: Günlük 5 öğün, 5 AI sorusu
- Premium plan: Aylık 100 öğün, 100 AI sorusu
- Premium Plus: Sınırsız

### Gelecek Özellikler (Potansiyel)
- ⏳ Öğün düzenleme
- ⏳ Sosyal özellikler (arkadaş ekleme)
- ⏳ Besin veritabanı entegrasyonu
- ⏳ Wearable cihaz entegrasyonu
- ⏳ Diyetisyen entegrasyonu
- ⏳ Çoklu dil desteği
- ⏳ Tema seçenekleri (light/dark)

---

## 🚀 Deployment

### Gereksinimler
- Firebase Blaze planı (Cloud Functions için)
- Google Play Console hesabı
- App Store Connect hesabı (iOS için)
- AdMob hesabı
- OpenAI API anahtarı

### Build Komutları
```bash
# Android
flutter build apk --release
flutter build appbundle --release

# iOS
flutter build ios --release
```

---

## 📞 Destek ve İletişim

- **Versiyon**: 1.0.0+1
- **Son Güncelleme**: 2024
- **Platform**: Flutter (Dart)
- **Backend**: Firebase

---

**Not**: Bu doküman, uygulamanın mevcut durumunu yansıtmaktadır. Özellikler zamanla güncellenebilir ve genişletilebilir.

