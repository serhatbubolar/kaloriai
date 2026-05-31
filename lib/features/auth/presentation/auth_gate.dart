import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../core/services/locale_service.dart';
import '../../../core/services/user_service.dart';
import '../../home/presentation/home_shell.dart';
import 'auth_screen.dart';
import 'language_selection_dialog.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final _userService = UserService();
  final _localeService = LocaleService.instance;
  bool _hasCheckedLanguage = false;

  @override
  void initState() {
    super.initState();
    _checkLanguageSelection();
  }

  Future<void> _checkLanguageSelection() async {
    final hasSelected = await _localeService.hasSelectedLanguage();
    if (!hasSelected && mounted) {
      // İlk girişte dil seçimi göster
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _showLanguageSelection();
      });
    }
    setState(() {
      _hasCheckedLanguage = true;
    });
  }

  Future<void> _showLanguageSelection() async {
    if (!mounted) return;
    
    try {
      final result = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => const LanguageSelectionDialog(),
      );
      
      if (result == true && mounted) {
        // Dil değişti, locale notifier otomatik güncellenecek
        // Sadece kontrolü tamamla
        setState(() {
          _hasCheckedLanguage = true;
        });
      } else if (result == null && mounted) {
        // Dialog kapatıldı ama dil seçilmedi, varsayılan dil seç
        await _localeService.setLocale('tr');
        await _localeService.markLanguageSelected();
        setState(() {
          _hasCheckedLanguage = true;
        });
      }
    } catch (e) {
      // Hata durumunda varsayılan dil seç ve devam et
      if (mounted) {
        await _localeService.setLocale('tr');
        await _localeService.markLanguageSelected();
        setState(() {
          _hasCheckedLanguage = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasCheckedLanguage) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          final user = snapshot.data!;
          // Kullanıcı giriş yaptığında users collection'ında kayıt yoksa oluştur
          _ensureUserExists(user);
          return const HomeShell();
        }
        return const AuthScreen();
      },
    );
  }

  Future<void> _ensureUserExists(User user) async {
    try {
      final exists = await _userService.userExists(user.uid);
      if (!exists) {
        await _userService.createOrUpdateUser(
          userId: user.uid,
          email: user.email ?? '',
          displayName: user.displayName,
        );
      }
    } catch (e) {
      // Sessizce geç, kritik değil
    }
  }
}

