import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/services/openai_service.dart';
import '../../../core/services/subscription_service.dart';
import '../../../core/services/user_service.dart';
import '../../../l10n/app_localizations.dart';
import '../../meal_log/controllers/meal_log_controller.dart';
import '../../meal_log/models/meal_entry.dart';
import '../../profile/models/user_settings.dart';

class AiAssistantPage extends ConsumerStatefulWidget {
  const AiAssistantPage({super.key});

  @override
  ConsumerState<AiAssistantPage> createState() => _AiAssistantPageState();
}

class _AiAssistantPageState extends ConsumerState<AiAssistantPage> {
  final _controller = TextEditingController();
  final _openAIService = OpenAIService();
  final _userService = UserService();
  final _firestore = FirebaseFirestore.instance;
  bool _isLoading = false;
  MealEntry? _selectedMeal;
  List<MealEntry> _allMeals = [];
  bool _isLoadingMeals = true;

  List<_AssistantMessage> get _initialMessages {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) {
      return [
        _AssistantMessage(
          role: MessageRole.assistant,
          text: 'Merhaba! Öğünlerini birlikte analiz edelim. Bugün nasıl hissediyorsun?',
        ),
      ];
    }
    
    final locale = Localizations.localeOf(context);
    final languageCode = locale.languageCode;
    
    final greetings = {
      'tr': 'Merhaba! Öğünlerini birlikte analiz edelim. Bugün nasıl hissediyorsun?',
      'en': 'Hello! Let\'s analyze your meals together. How are you feeling today?',
      'de': 'Hallo! Lass uns deine Mahlzeiten zusammen analysieren. Wie fühlst du dich heute?',
      'it': 'Ciao! Analizziamo insieme i tuoi pasti. Come ti senti oggi?',
      'fr': 'Bonjour! Analysons ensemble tes repas. Comment te sens-tu aujourd\'hui?',
    };
    
    return [
      _AssistantMessage(
        role: MessageRole.assistant,
        text: greetings[languageCode] ?? greetings['en']!,
      ),
    ];
  }
  
  final _messages = <_AssistantMessage>[];

  @override
  void initState() {
    super.initState();
    _loadAllMeals();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_messages.isEmpty) {
        setState(() {
          _messages.addAll(_initialMessages);
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadAllMeals() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() {
        _isLoadingMeals = false;
      });
      return;
    }

    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('meals')
          .orderBy('timestamp', descending: true)
          .limit(30) // Son 30 öğünü getir
          .get();

      final meals = <MealEntry>[];
      for (final doc in snapshot.docs) {
        try {
          final data = doc.data() as Map<String, dynamic>?;
          if (data == null) continue;
          final meal = MealEntry.fromMap(doc.id, data);
          meals.add(meal);
        } catch (e) {
          debugPrint('Öğün parse hatası (${doc.id}): $e');
          continue;
        }
      }

      setState(() {
        _allMeals = meals;
        _isLoadingMeals = false;
      });
    } catch (e) {
      debugPrint('Öğün yükleme hatası: $e');
      setState(() {
        _isLoadingMeals = false;
      });
    }
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isLoading) return;

    // AI soru hakkı kontrolü
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final subscriptionService = SubscriptionService();
      final hasCredit = await subscriptionService.useAiQuestionCredit(user.uid);
      if (!hasCredit) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'AI soru hakkınız kalmadı. Hak kazan sayfasından reklam izleyerek hak kazanabilirsiniz.',
              ),
              backgroundColor: Colors.redAccent,
              duration: Duration(seconds: 3),
            ),
          );
        }
        return;
      }
    }

    setState(() {
      _messages.add(_AssistantMessage(role: MessageRole.user, text: text));
      _controller.clear();
      _isLoading = true;
    });

    try {
      // Kullanıcının öğün verilerini al
      final meals = ref.read(mealLogProvider);
      final user = FirebaseAuth.instance.currentUser;

      UserSettings? userSettings;
      if (user != null) {
        try {
          userSettings = await _userService.getUserSettings(user.uid);
        } catch (e) {
          // Hata durumunda varsayılan ayarları kullan
        }
      }

      // Son 7 günün öğünlerini hazırla
      final now = DateTime.now();
      final weekAgo = now.subtract(const Duration(days: 7));
      final recentMeals = meals
          .where((meal) => meal.timestamp.isAfter(weekAgo))
          .map(
            (meal) => {
              'title': meal.title,
              'totalCalories': meal.totalCalories,
              'totalProtein': meal.totalProtein,
              'totalCarbs': meal.totalCarbs,
              'timestamp': DateFormat(
                'dd.MM.yyyy HH:mm',
                'tr_TR',
              ).format(meal.timestamp),
            },
          )
          .toList();

      // Kullanıcı hedeflerini hazırla
      final userGoals = userSettings != null
          ? {
              'calorieGoal': userSettings.dailyCalorieGoal,
              'proteinGoal': userSettings.dailyProteinGoal,
              'carbsGoal': userSettings.dailyCarbsGoal,
              'activityLevel': userSettings.activityLevel.label,
            }
          : null;

      // Konuşma geçmişini hazırla
      final conversationHistory = _messages
          .where(
            (msg) =>
                msg.role != MessageRole.assistant ||
                msg.text !=
                    'Merhaba! Öğünlerini birlikte analiz edelim. Bugün nasıl hissediyorsun?',
          )
          .map(
            (msg) => {
              'role': msg.role == MessageRole.user ? 'user' : 'assistant',
              'content': msg.text,
            },
          )
          .toList();

      // Seçilen öğünü context'e ekle
      Map<String, dynamic>? selectedMealContext;
      if (_selectedMeal != null) {
        selectedMealContext = {
          'title': _selectedMeal!.title,
          'description': _selectedMeal!.description,
          'totalCalories': _selectedMeal!.totalCalories,
          'totalProtein': _selectedMeal!.totalProtein,
          'totalCarbs': _selectedMeal!.totalCarbs,
          'timestamp': DateFormat(
            'dd.MM.yyyy HH:mm',
            'tr_TR',
          ).format(_selectedMeal!.timestamp),
          'items': _selectedMeal!.items
              .map(
                (item) => {
                  'name': item.name,
                  'amount': item.amount,
                  'size': item.size,
                  'calories': item.calories,
                  'protein': item.protein,
                  'carbs': item.carbs,
                },
              )
              .toList(),
        };
      }

      // Kullanıcı mesajına seçilen öğün bilgisini ekle
      String enhancedMessage = text;
      if (_selectedMeal != null) {
        enhancedMessage =
            'Bu öğün hakkında soruyorum: "${_selectedMeal!.title}" (${_selectedMeal!.totalCalories} kcal, ${_selectedMeal!.totalProtein}g protein, ${_selectedMeal!.totalCarbs}g karbonhidrat). $text';
      }

      // Mevcut dili al
      final locale = Localizations.localeOf(context);
      final languageCode = locale.languageCode;
      
      // OpenAI API'ye istek gönder
      final response = await _openAIService.chatWithAssistant(
        userMessage: enhancedMessage,
        conversationHistory: conversationHistory,
        recentMeals: recentMeals.isNotEmpty ? recentMeals : null,
        userGoals: userGoals,
        selectedMeal: selectedMealContext,
        languageCode: languageCode,
      );

      setState(() {
        _messages.add(
          _AssistantMessage(role: MessageRole.assistant, text: response),
        );
        _isLoading = false;
        // Mesaj gönderildikten sonra seçimi temizle
        _selectedMeal = null;
      });
    } catch (e) {
      final l10n = AppLocalizations.of(context);
      setState(() {
        _messages.add(
          _AssistantMessage(
            role: MessageRole.assistant,
            text: l10n?.errorOccurredWithDetails(e.toString()) ?? 'Üzgünüm, bir hata oluştu. Lütfen tekrar deneyin. Hata: $e',
          ),
        );
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_messages.length == 1)
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF3B6FB6), Color(0xFF3A8D72)],
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF3A8D72).withValues(alpha: 0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.psychology,
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    AppLocalizations.of(context)!.aiDietitianAssistant,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppLocalizations.of(context)!.analyzesMeals,
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          )
        else
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _messages.length + (_isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length && _isLoading) {
                  // Yükleniyor göstergesi
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E2530),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFF3A8D72),
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          Text(
                            'Yazıyor...',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final message = _messages[index];
                final isUser = message.role == MessageRole.user;
                return Align(
                  alignment: isUser
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.75,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      gradient: isUser
                          ? const LinearGradient(
                              colors: [Color(0xFF3B6FB6), Color(0xFF3A8D72)],
                            )
                          : null,
                      color: isUser ? null : const Color(0xFF1E2530),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(20),
                        topRight: const Radius.circular(20),
                        bottomLeft: Radius.circular(isUser ? 20 : 4),
                        bottomRight: Radius.circular(isUser ? 4 : 20),
                      ),
                      boxShadow: isUser
                          ? [
                              BoxShadow(
                                color: const Color(
                                  0xFF3A8D72,
                                ).withValues(alpha: 0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ]
                          : null,
                    ),
                    child: Text(
                      message.text,
                      style: TextStyle(
                        color: isUser ? Colors.white : Colors.white,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        // Öğün seçim listesi
        if (!_isLoadingMeals && _allMeals.isNotEmpty)
          Container(
            height: 100,
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Öğün Seç (Opsiyonel)',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _allMeals.length,
                    itemBuilder: (context, index) {
                      final meal = _allMeals[index];
                      final isSelected = _selectedMeal?.id == meal.id;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedMeal = isSelected ? null : meal;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? const LinearGradient(
                                    colors: [
                                      Color(0xFF3B6FB6),
                                      Color(0xFF3A8D72),
                                    ],
                                  )
                                : null,
                            color: isSelected ? null : const Color(0xFF1E2530),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.transparent
                                  : Colors.white.withValues(alpha: 0.2),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                meal.title,
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${meal.totalCalories} kcal',
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white70
                                      : Colors.white60,
                                  fontSize: 11,
                                ),
                              ),
                              Text(
                                DateFormat(
                                  'dd.MM',
                                  'tr_TR',
                                ).format(meal.timestamp),
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white70
                                      : Colors.white60,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF1E2530),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: InputDecoration(
                      hintText: _selectedMeal != null
                          ? '${_selectedMeal!.title} hakkında sor...'
                          : 'AI asistanına sor...',
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      suffixIcon: _selectedMeal != null
                          ? IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () {
                                setState(() {
                                  _selectedMeal = null;
                                });
                              },
                              tooltip: 'Öğün seçimini kaldır',
                            )
                          : null,
                    ),
                    minLines: 1,
                    maxLines: 4,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  margin: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF3B6FB6), Color(0xFF3A8D72)],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF3A8D72).withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: IconButton(
                    onPressed: _isLoading ? null : _sendMessage,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Icon(Icons.send_rounded, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

enum MessageRole { user, assistant }

class _AssistantMessage {
  _AssistantMessage({required this.role, required this.text});

  final MessageRole role;
  final String text;
}
