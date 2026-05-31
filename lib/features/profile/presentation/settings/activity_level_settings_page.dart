import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../controllers/profile_controller.dart';
import '../../models/user_settings.dart';

class ActivityLevelSettingsPage extends ConsumerStatefulWidget {
  const ActivityLevelSettingsPage({super.key});

  @override
  ConsumerState<ActivityLevelSettingsPage> createState() =>
      _ActivityLevelSettingsPageState();
}

class _ActivityLevelSettingsPageState
    extends ConsumerState<ActivityLevelSettingsPage> {
  bool _isSaving = false;

  Future<void> _save(ActivityLevel level) async {
    setState(() => _isSaving = true);

    try {
      await ref.read(profileSettingsProvider.notifier).updateActivityLevel(level);

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context)!.activityLevelUpdated),
            backgroundColor: const Color(0xFF3A8D72),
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
  Widget build(BuildContext context) {
    final currentLevel = ref.watch(profileSettingsProvider).activityLevel;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.activityLevel),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: ActivityLevel.values.map((level) {
          final isSelected = level == currentLevel;
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: InkWell(
              onTap: _isSaving ? null : () => _save(level),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isSelected
                        ? const Color(0xFF3A8D72)
                        : Colors.transparent,
                    width: 2,
                  ),
                  gradient: isSelected
                      ? LinearGradient(
                          colors: [
                            const Color(0xFF3A8D72).withValues(alpha: 0.1),
                            const Color(0xFF3B6FB6).withValues(alpha: 0.05),
                          ],
                        )
                      : null,
                ),
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF3A8D72)
                            : const Color(0xFF3A8D72).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.run_circle,
                        color: isSelected ? Colors.white : const Color(0xFF3A8D72),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            level.label,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: isSelected
                                  ? const Color(0xFF3A8D72)
                                  : Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            level.description,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withValues(alpha: 0.7),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      const Icon(
                        Icons.check_circle,
                        color: Color(0xFF3A8D72),
                        size: 24,
                      ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

