import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

import 'app/app_router.dart';
import 'app/theme.dart';
import 'core/services/ad_service.dart';
import 'core/services/iap_service.dart';
import 'core/services/locale_service.dart';
import 'core/services/message_notification_service.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _loadEnv();
  
  // Dil servisinden varsayılan dili al
  try {
    final localeService = LocaleService.instance;
    final locale = await localeService.getLocale();
    final localeCode = '${locale.languageCode}_${locale.countryCode}';
    Intl.defaultLocale = localeCode;
    try {
      await initializeDateFormatting(localeCode);
    } catch (e) {
      // Date formatting yüklenemezse varsayılan locale kullan
      debugPrint('Date formatting yüklenemedi: $e');
      await initializeDateFormatting('tr_TR');
    }
  } catch (e) {
    // Hata durumunda varsayılan dil kullan
    debugPrint('Locale yüklenemedi: $e');
    Intl.defaultLocale = 'tr_TR';
    await initializeDateFormatting('tr_TR');
  }
  
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await AdService.instance.initialize();
  await IAPService.instance.initialize();
  await MessageNotificationService.instance.initialize();
  runApp(const ProviderScope(child: KaloriaiApp()));
}

Future<void> _loadEnv() async {
  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    debugPrint('dotenv yüklenemedi, dart-define kullanılacak: $e');
  }
}

class KaloriaiApp extends ConsumerStatefulWidget {
  const KaloriaiApp({super.key});

  @override
  ConsumerState<KaloriaiApp> createState() => _KaloriaiAppState();
}

class _KaloriaiAppState extends ConsumerState<KaloriaiApp> {
  Locale _locale = const Locale('tr', 'TR');
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadLocale();
    // Locale değişikliklerini dinle
    LocaleService.instance.localeNotifier.addListener(_onLocaleChanged);
  }

  @override
  void dispose() {
    LocaleService.instance.localeNotifier.removeListener(_onLocaleChanged);
    super.dispose();
  }

  void _onLocaleChanged() {
    if (mounted) {
      setState(() {
        _locale = LocaleService.instance.localeNotifier.value;
      });
    }
  }

  Future<void> _loadLocale() async {
    final locale = await LocaleService.instance.getLocale();
    if (mounted) {
      setState(() {
        _locale = locale;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    final GoRouter router = ref.watch(goRouterProvider);
    return MaterialApp.router(
      title: 'Kaloriai',
      theme: buildKaloriaiTheme(),
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      locale: _locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: LocaleService.supportedLocales,
    );
  }
}
