import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/locale_service.dart';
import '../../../../l10n/app_localizations.dart';
import '../../controllers/profile_controller.dart';

class AppSettingsPage extends ConsumerStatefulWidget {
  const AppSettingsPage({super.key});

  @override
  ConsumerState<AppSettingsPage> createState() => _AppSettingsPageState();
}

class _AppSettingsPageState extends ConsumerState<AppSettingsPage> {
  bool _isSaving = false;
  String? _currentLanguage;

  Future<void> _updateNotifications(bool value) async {
    setState(() => _isSaving = true);

    try {
      await ref
          .read(profileSettingsProvider.notifier)
          .updateNotifications(value);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              value ? 'Bildirimler açıldı 🔔' : 'Bildirimler kapatıldı 🔕',
            ),
            backgroundColor: const Color(0xFF3A8D72),
            duration: const Duration(seconds: 1),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _loadCurrentLanguage();
  }

  Future<void> _loadCurrentLanguage() async {
    final locale = await LocaleService.instance.getLocale();
    setState(() {
      _currentLanguage = locale.languageCode;
    });
  }

  Future<void> _changeLanguage(String languageCode) async {
    await LocaleService.instance.setLocale(languageCode);
    setState(() {
      _currentLanguage = languageCode;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.success),
          backgroundColor: const Color(0xFF3A8D72),
          duration: const Duration(seconds: 1),
        ),
      );
      // Locale değişti, sayfayı kapat
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(profileSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: ListTile(
              title: Text(
                l10n.language,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                _currentLanguage != null
                    ? LocaleService.languageNames[_currentLanguage] ??
                          _currentLanguage!
                    : l10n.selectLanguage,
              ),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF3A8D72).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.language, color: Color(0xFF3A8D72)),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(l10n.selectLanguage),
                    content: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: LocaleService.supportedLocales.map((locale) {
                          final code = locale.languageCode;
                          final name =
                              LocaleService.languageNames[code] ?? code;

                          return RadioListTile<String>(
                            title: Text(name),
                            value: code,
                            groupValue: _currentLanguage,
                            onChanged: (value) {
                              if (value != null) {
                                _changeLanguage(value);
                              }
                            },
                            activeColor: const Color(0xFF3A8D72),
                          );
                        }).toList(),
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(l10n.cancel),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: SwitchListTile(
              title: Text(
                l10n.settings,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text('Öğün hatırlatmaları ve günlük özetler'),
              value: settings.notificationsEnabled,
              onChanged: _isSaving ? null : _updateNotifications,
              secondary: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFC45B5B).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.notifications,
                  color: Color(0xFFC45B5B),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              title: const Text(
                'Hakkında',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: const Text('Uygulama versiyonu ve bilgileri'),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B6FB6).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.info_outline, color: Color(0xFF3B6FB6)),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(l10n.appName),
                    content: Text('Kalori takip uygulaması\nVersiyon: 1.0.0'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(l10n.save),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
