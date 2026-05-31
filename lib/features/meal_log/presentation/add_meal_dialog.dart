import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/services/ad_service.dart';
import '../../../core/services/openai_service.dart';
import '../../../core/services/points_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/services/subscription_service.dart';
import '../../../l10n/app_localizations.dart';
import '../controllers/meal_log_controller.dart';
import '../models/meal_entry.dart';

class AddMealDialog extends ConsumerStatefulWidget {
  const AddMealDialog({super.key});

  @override
  ConsumerState<AddMealDialog> createState() => _AddMealDialogState();
}

class _AddMealDialogState extends ConsumerState<AddMealDialog> {
  final _openAIService = OpenAIService();
  final _storageService = StorageService();
  final _picker = ImagePicker();
  final _interstitialAdManager = InterstitialAdManager();

  File? _selectedImage;
  bool _isAnalyzing = false;
  bool _isSaving = false;
  String? _error;

  // Düzenlenebilir alanlar
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final List<EditableMealItem> _editableItems = [];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    for (final item in _editableItems) {
      item.dispose();
    }
    _interstitialAdManager.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _error = null;
          _titleController.clear();
          _descriptionController.clear();
          _editableItems.clear();
        });
        await _analyzeImage();
      }
    } catch (e) {
      setState(() {
        _error = 'Fotoğraf seçilemedi: $e';
      });
    }
  }

  Future<void> _pickImageFromGallery() async {
    try {
      final image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
          _error = null;
          _titleController.clear();
          _descriptionController.clear();
          _editableItems.clear();
        });
        await _analyzeImage();
      }
    } catch (e) {
      setState(() {
        _error = 'Fotoğraf seçilemedi: $e';
      });
    }
  }

  Future<void> _analyzeImage() async {
    if (_selectedImage == null) return;

    setState(() {
      _isAnalyzing = true;
      _error = null;
    });

    try {
      final result = await _openAIService.analyzeMealImage(_selectedImage!);
      setState(() {
        _isAnalyzing = false;
        // AI sonuçlarını düzenlenebilir alanlara aktar
        _titleController.text = result.title;
        _descriptionController.text = result.description;
        _editableItems.clear();
        _editableItems.addAll(
          result.items.map(
            (item) => EditableMealItem(
              name: item.name,
              amount: item.amount,
              size: item.size,
              calories: item.calories,
              protein: item.protein,
              carbs: item.carbs,
            ),
          ),
        );
      });
    } catch (e) {
      setState(() {
        _error = 'Analiz başarısız: $e';
        _isAnalyzing = false;
      });
    }
  }

  void _addNewItem() {
    setState(() {
      _editableItems.add(
        EditableMealItem(
          name: '',
          amount: '',
          size: 'Orta',
          calories: 0,
          protein: 0.0,
          carbs: 0.0,
        ),
      );
    });
  }

  void _removeItem(int index) {
    setState(() {
      _editableItems.removeAt(index);
    });
  }

  int _calculateTotalCalories() {
    return _editableItems.fold(0, (sum, item) => sum + item.calories);
  }

  double _calculateTotalProtein() {
    return _editableItems.fold(0.0, (sum, item) => sum + item.protein);
  }

  double _calculateTotalCarbs() {
    return _editableItems.fold(0.0, (sum, item) => sum + item.carbs);
  }

  Future<void> _saveMeal() async {
    if (_selectedImage == null || _titleController.text.trim().isEmpty) {
      setState(() {
        _error = AppLocalizations.of(context)!.titleAndPhotoRequired;
      });
      return;
    }

    if (_editableItems.isEmpty) {
      setState(() {
        _error = AppLocalizations.of(context)!.atLeastOneItemRequired;
      });
      return;
    }

    // Öğün ekleme hakkı kontrolü
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final subscriptionService = SubscriptionService();
      final hasCredit = await subscriptionService.useMealCredit(user.uid);
      if (!hasCredit) {
        setState(() {
          _error =
              'Öğün ekleme hakkınız kalmadı. Hak kazan sayfasından reklam izleyerek hak kazanabilirsiniz.';
        });
        return;
      }
    }

    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      // Fotoğrafı yükle
      final photoUrl = await _storageService.uploadMealImage(_selectedImage!);

      // Öğünü oluştur
      final meal = MealEntry(
        id: '',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        timestamp: DateTime.now(),
        items: _editableItems
            .map(
              (item) => MealItem(
                name: item.nameController.text.trim(),
                amount: item.amountController.text.trim(),
                size: item.size,
                calories: item.calories,
                protein: item.protein,
                carbs: item.carbs,
              ),
            )
            .where((item) => item.name.isNotEmpty)
            .toList(),
        totalCalories: _calculateTotalCalories(),
        totalProtein: _calculateTotalProtein(),
        totalCarbs: _calculateTotalCarbs(),
        photoUrl: photoUrl,
      );

      // Firestore'a kaydet
      await ref.read(mealLogProvider.notifier).addMeal(meal);

      // Verileri yeniden yükle
      await ref.read(mealLogProvider.notifier).loadMeals();

      // Puan sistemi: yemek kaydı
      Map<String, dynamic>? mealResult;
      if (user != null) {
        final pointsService = PointsService();
        mealResult = await pointsService.onMealLogged(user.uid);
      }

      if (mounted) {
        Navigator.of(context).pop();

        // Premium değilse interstitial reklam göster, sonra başarı diyaloğu
        if (user != null) {
          final subscriptionService = SubscriptionService();
          final subscription = await subscriptionService.getSubscription(
            user.uid,
          );
          if (!subscription.isPremium) {
            await _interstitialAdManager.loadInterstitial();
            await Future.delayed(const Duration(milliseconds: 500));
            await _interstitialAdManager.show();
          }
        }

        // Başarı diyaloğu göster
        if (mounted) {
          _showMealSuccessDialog(
            context,
            mealsLogged: mealResult?['mealsLogged'] ?? 0,
            pointEarned: mealResult?['pointEarned'] ?? false,
            totalPoints: mealResult?['totalPoints'] ?? 0,
            userId: user?.uid,
          );
        }
      }
    } catch (e) {
      setState(() {
        _error = 'Kayıt başarısız: $e';
        _isSaving = false;
      });
    }
  }

  void _showMealSuccessDialog(
    BuildContext context, {
    required int mealsLogged,
    required bool pointEarned,
    required int totalPoints,
    String? userId,
  }) {
    showDialog(
      context: context,
      builder: (context) => _MealSuccessDialog(
        mealsLogged: mealsLogged,
        pointEarned: pointEarned,
        totalPoints: totalPoints,
        userId: userId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: Container(
        constraints: const BoxConstraints(maxHeight: 700),
        decoration: BoxDecoration(
          color: const Color(0xFF161B22),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF3B6FB6), Color(0xFF3A8D72)],
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.add_a_photo, color: Colors.white),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Yeni Öğün Ekle',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Fotoğraf seçimi
                    if (_selectedImage == null)
                      Container(
                        height: 200,
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E2530),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.camera_alt_outlined,
                              size: 64,
                              color: Color(0xFF3B6FB6),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Fotoğraf çek veya galeriden seç',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ElevatedButton.icon(
                                  onPressed: _pickImage,
                                  icon: const Icon(Icons.camera_alt),
                                  label: const Text('Kamera'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF3B6FB6),
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                ElevatedButton.icon(
                                  onPressed: _pickImageFromGallery,
                                  icon: const Icon(Icons.photo_library),
                                  label: const Text('Galeri'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF3A8D72),
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    else ...[
                      // Seçilen fotoğraf
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Stack(
                          children: [
                            Image.file(
                              _selectedImage!,
                              height: 200,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                            if (_isAnalyzing)
                              Container(
                                height: 200,
                                color: Colors.black.withValues(alpha: 0.7),
                                child: Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const CircularProgressIndicator(
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                              Color(0xFF3A8D72),
                                            ),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        AppLocalizations.of(
                                          context,
                                        )!.aiAnalyzing,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Başlık
                      TextField(
                        controller: _titleController,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(context)!.mealTitle,
                          prefixIcon: const Icon(Icons.restaurant_menu),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Açıklama
                      TextField(
                        controller: _descriptionController,
                        decoration: InputDecoration(
                          labelText: AppLocalizations.of(
                            context,
                          )!.mealDescription,
                          prefixIcon: const Icon(Icons.description),
                        ),
                        maxLines: 2,
                      ),
                      const SizedBox(height: 20),
                      // İçerik başlığı
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.content,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextButton.icon(
                            onPressed: _addNewItem,
                            icon: const Icon(Icons.add, size: 18),
                            label: Text(
                              AppLocalizations.of(context)!.addNewItem,
                            ),
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFF3A8D72),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Öğeler listesi
                      ...List.generate(_editableItems.length, (index) {
                        final item = _editableItems[index];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E2530),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(
                                0xFF3A8D72,
                              ).withValues(alpha: 0.3),
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: item.nameController,
                                      decoration: InputDecoration(
                                        labelText: AppLocalizations.of(
                                          context,
                                        )!.foodName,
                                        isDense: true,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.redAccent,
                                    ),
                                    onPressed: () => _removeItem(index),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: TextField(
                                      controller: item.amountController,
                                      decoration: InputDecoration(
                                        labelText: AppLocalizations.of(
                                          context,
                                        )!.amount,
                                        isDense: true,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 12,
                                            ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    flex: 2,
                                    child: DropdownButtonFormField<String>(
                                      initialValue: item.size,
                                      decoration: InputDecoration(
                                        labelText: AppLocalizations.of(
                                          context,
                                        )!.size,
                                        isDense: true,
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 12,
                                        ),
                                      ),
                                      style: const TextStyle(fontSize: 14),
                                      items: const [
                                        DropdownMenuItem(
                                          value: 'Küçük',
                                          child: Text(
                                            'Küçük',
                                            style: TextStyle(fontSize: 14),
                                          ),
                                        ),
                                        DropdownMenuItem(
                                          value: 'Orta',
                                          child: Text(
                                            'Orta',
                                            style: TextStyle(fontSize: 14),
                                          ),
                                        ),
                                        DropdownMenuItem(
                                          value: 'Büyük',
                                          child: Text(
                                            'Büyük',
                                            style: TextStyle(fontSize: 14),
                                          ),
                                        ),
                                      ],
                                      onChanged: (value) {
                                        setState(() {
                                          item.size = value ?? 'Orta';
                                        });
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    flex: 2,
                                    child: TextField(
                                      controller: item.caloriesController,
                                      decoration: const InputDecoration(
                                        labelText: 'Kalori',
                                        isDense: true,
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 12,
                                        ),
                                      ),
                                      keyboardType: TextInputType.number,
                                      onChanged: (value) {
                                        setState(() {
                                          item.calories =
                                              int.tryParse(value) ?? 0;
                                        });
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: item.proteinController,
                                      decoration: const InputDecoration(
                                        labelText: 'Protein (g)',
                                        isDense: true,
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 12,
                                        ),
                                      ),
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      onChanged: (value) {
                                        setState(() {
                                          item.protein =
                                              double.tryParse(value) ?? 0.0;
                                        });
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: TextField(
                                      controller: item.carbsController,
                                      decoration: const InputDecoration(
                                        labelText: 'Karbonhidrat (g)',
                                        isDense: true,
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 12,
                                        ),
                                      ),
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      onChanged: (value) {
                                        setState(() {
                                          item.carbs =
                                              double.tryParse(value) ?? 0.0;
                                        });
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      }),
                      const SizedBox(height: 16),
                      // Toplam değerler
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF3B6FB6), Color(0xFF3A8D72)],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Toplam Kalori',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.local_fire_department,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${_calculateTotalCalories()} kcal',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Column(
                                  children: [
                                    const Text(
                                      'Protein',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${_calculateTotalProtein().toStringAsFixed(1)}g',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  children: [
                                    const Text(
                                      'Karbonhidrat',
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${_calculateTotalCarbs().toStringAsFixed(1)}g',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                    // Hata mesajı
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.redAccent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.redAccent.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Colors.redAccent,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _error!,
                                style: const TextStyle(
                                  color: Colors.redAccent,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            // Footer butonları
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E2530),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.3),
                        ),
                      ),
                      child: const Text('İptal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed:
                          (_selectedImage != null &&
                              _titleController.text.trim().isNotEmpty &&
                              !_isSaving)
                          ? _saveMeal
                          : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF3A8D72),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Text('Kaydet'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Yemek kaydı başarı diyaloğu - puan bilgisi ve ödüllü reklam butonu
class _MealSuccessDialog extends StatefulWidget {
  const _MealSuccessDialog({
    required this.mealsLogged,
    required this.pointEarned,
    required this.totalPoints,
    this.userId,
  });

  final int mealsLogged;
  final bool pointEarned;
  final int totalPoints;
  final String? userId;

  @override
  State<_MealSuccessDialog> createState() => _MealSuccessDialogState();
}

class _MealSuccessDialogState extends State<_MealSuccessDialog> {
  final _rewardedAdManager = RewardedAdManager();
  final _pointsService = PointsService();
  bool _isWatchingAd = false;
  bool _adWatched = false;
  int _currentPoints = 0;

  @override
  void initState() {
    super.initState();
    _currentPoints = widget.totalPoints;
    _rewardedAdManager.loadRewardedAd();
  }

  @override
  void dispose() {
    _rewardedAdManager.dispose();
    super.dispose();
  }

  Future<void> _watchAd() async {
    if (widget.userId == null) return;

    final canWatch =
        await _pointsService.canWatchAdForPoints(widget.userId!);
    if (!canWatch) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bugünkü reklam izleme limitine ulaştın'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    setState(() {
      _isWatchingAd = true;
    });

    await _rewardedAdManager.show(
      onRewarded: () async {
        final earned = await _pointsService.onAdWatched(widget.userId!);
        if (earned && mounted) {
          setState(() {
            _adWatched = true;
            _currentPoints++;
          });
        }
      },
    );

    if (mounted) {
      setState(() {
        _isWatchingAd = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: const Color(0xFF161B22),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFF3A8D72).withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Başarı ikonu
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF3B6FB6), Color(0xFF3A8D72)],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF3A8D72).withValues(alpha: 0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 40,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Kaydedildi!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            if (widget.pointEarned) ...[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFC49A3C).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFFC49A3C).withValues(alpha: 0.5),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.stars, color: Color(0xFFC49A3C), size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '+1 puan kazandın! (${widget.mealsLogged}/3 günlük hedef)',
                      style: const TextStyle(
                        color: Color(0xFFC49A3C),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ] else ...[
              Text(
                '${widget.mealsLogged}/3 yemek kaydettin',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 15,
                ),
              ),
              if (widget.mealsLogged < 3)
                Text(
                  '${3 - widget.mealsLogged} yemek daha kaydet, 1 puan kazan!',
                  style: const TextStyle(
                    color: Color(0xFF3B6FB6),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
            const SizedBox(height: 8),
            Text(
              'Toplam: $_currentPoints puan',
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 20),
            // Reklam izle butonu
            if (!_adWatched)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _isWatchingAd ? null : _watchAd,
                  icon: _isWatchingAd
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.play_circle_filled),
                  label: Text(
                    _isWatchingAd
                        ? 'Yükleniyor...'
                        : 'Reklam İzleyerek +1 Puan Kazan',
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFC49A3C),
                    foregroundColor: Colors.black87,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF3A8D72).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle, color: Color(0xFF3A8D72)),
                    SizedBox(width: 8),
                    Text(
                      '+1 puan eklendi!',
                      style: TextStyle(
                        color: Color(0xFF3A8D72),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Kapat',
                style: TextStyle(color: Colors.white54),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class EditableMealItem {
  EditableMealItem({
    required String name,
    required String amount,
    required this.size,
    required this.calories,
    this.protein = 0.0,
    this.carbs = 0.0,
  }) : nameController = TextEditingController(text: name),
       amountController = TextEditingController(text: amount),
       caloriesController = TextEditingController(text: calories.toString()),
       proteinController = TextEditingController(
         text: protein.toStringAsFixed(1),
       ),
       carbsController = TextEditingController(text: carbs.toStringAsFixed(1));

  final TextEditingController nameController;
  final TextEditingController amountController;
  final TextEditingController caloriesController;
  final TextEditingController proteinController;
  final TextEditingController carbsController;
  String size;
  int calories;
  double protein;
  double carbs;

  void dispose() {
    nameController.dispose();
    amountController.dispose();
    caloriesController.dispose();
    proteinController.dispose();
    carbsController.dispose();
  }
}
