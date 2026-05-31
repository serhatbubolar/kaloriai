# Firebase Cloud Functions - Kaloriai

Bu klasör, Kaloriai uygulaması için Firebase Cloud Functions içerir.

## Özellikler

1. **Bildirim Gönderme** (`sendNotification`)
   - `notifications` koleksiyonuna yeni kayıt eklendiğinde tetiklenir
   - FCM ile push notification gönderir
   - Tek kullanıcıya veya tüm kullanıcılara gönderebilir

2. **Zamanlanmış Mesaj Kontrolü** (`checkScheduledMessages`)
   - Her dakika çalışır (Cloud Scheduler)
   - Bekleyen zamanlanmış mesajları kontrol eder
   - Zamanı gelen mesajları gönderir

3. **Toplu Mesaj Gönderme** (`sendBulkMessage`)
   - `admin_messages` koleksiyonuna yeni kayıt eklendiğinde tetiklenir
   - Tüm kullanıcıların `messages` koleksiyonuna mesaj ekler

## Kurulum

### 1. Node.js ve npm Kurulumu

Node.js 18 veya üzeri gereklidir:
- [Node.js İndir](https://nodejs.org/)

### 2. Firebase CLI Kurulumu

```bash
npm install -g firebase-tools
firebase login
```

### 3. Bağımlılıkları Yükle

```bash
cd functions
npm install
```

### 4. Yerel Test (Opsiyonel)

```bash
firebase emulators:start --only functions
```

### 5. Deploy

```bash
firebase deploy --only functions
```

## Fonksiyonlar

### sendNotification
- **Tetikleyici**: `notifications/{notificationId}` oluşturulduğunda
- **Amaç**: Push notification gönderme
- **Kullanım**: Admin panelinden bildirim gönderildiğinde otomatik çalışır

### checkScheduledMessages
- **Tetikleyici**: Her 1 dakikada bir (Cloud Scheduler)
- **Amaç**: Zamanlanmış mesajları kontrol et ve gönder
- **Kullanım**: Otomatik çalışır, manuel tetikleme gerekmez

### sendBulkMessage
- **Tetikleyici**: `admin_messages/{messageId}` oluşturulduğunda
- **Amaç**: Toplu mesaj gönderme
- **Kullanım**: Admin panelinden toplu mesaj gönderildiğinde otomatik çalışır

## Firestore Yapısı

### notifications
```json
{
  "title": "Bildirim başlığı",
  "body": "Bildirim içeriği",
  "userId": "kullanıcı_id veya null",
  "data": {},
  "sent": false,
  "createdAt": Timestamp
}
```

### scheduled_messages
```json
{
  "title": "Mesaj başlığı",
  "body": "Mesaj içeriği",
  "scheduledTime": Timestamp,
  "status": "pending|sent|cancelled",
  "userIds": ["id1", "id2"] veya null,
  "createdAt": Timestamp
}
```

### admin_messages
```json
{
  "title": "Mesaj başlığı",
  "body": "Mesaj içeriği",
  "type": "bulk|scheduled",
  "totalSent": 100,
  "sent": false,
  "createdAt": Timestamp
}
```

## Notlar

- Cloud Scheduler için Firebase Blaze planı gereklidir (ücretli)
- Ücretsiz plan için zamanlanmış mesajlar manuel olarak kontrol edilebilir
- FCM token'ları kullanıcıların `users/{userId}/fcmToken` alanında saklanmalıdır
- Batch işlemleri 500'lük gruplar halinde yapılır (Firestore limiti)

## Sorun Giderme

### Functions deploy edilmiyor
- Firebase CLI'nin güncel olduğundan emin olun: `npm install -g firebase-tools@latest`
- Firebase projesine bağlı olduğunuzdan emin olun: `firebase projects:list`

### Zamanlanmış mesajlar çalışmıyor
- Firebase Blaze planına geçtiğinizden emin olun
- Cloud Scheduler'ın aktif olduğunu kontrol edin: Firebase Console > Functions > Triggers

### Bildirimler gönderilmiyor
- FCM token'larının kaydedildiğinden emin olun
- Firebase Console > Functions > Logs'ta hataları kontrol edin

