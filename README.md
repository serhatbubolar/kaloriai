# Kaloriai

Sportif temalı günlük kalori takibi, fotoğraflardan ChatGPT destekli öğün analizi, AI asistanı ve istatistik ekranları içeren Flutter uygulaması.

## Kurulum

```bash
flutter pub get
```

1. Firebase yapılandırma dosyalarını (`google-services.json`, `GoogleService-Info.plist`) ilgili platform klasörlerine kopyalayın.
2. FlutterFire CLI ile `lib/firebase_options.dart` dosyasını üretmiş olmalısınız (repo içinde mevcut).

## Ortam Değişkenleri

1. `env.example` dosyasını kopyalayın:
   ```bash
   cp env.example .env
   ```
2. `.env` içine OpenAI API anahtarınızı girin:
   ```
   OPENAI_API_KEY=sk-xxx
   VISION_ENDPOINT=https://api.openai.com/v1/responses
   ```
3. `.env` git tarafından takip edilmez; dağıtım ortamlarında ilgili dosyayı CI/CD üzerinde oluşturun veya `--dart-define` kullanarak aynı anahtarları aktarın.

Kod tarafında `EnvConfig.openAiKey` ile anahtara, `EnvConfig.visionEndpoint` ile varsayılan/özelleştirilmiş endpoint’e erişebilirsiniz.

## Çalıştırma

```bash
flutter run
```

Gerektiğinde `--dart-define` ile değişken geçebilirsiniz:
```bash
flutter run --dart-define=OPENAI_API_KEY=sk-xxx --dart-define=VISION_ENDPOINT=https://...
```

## Test

```bash
flutter analyze
flutter test
```
