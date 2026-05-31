import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;

import '../config/env_config.dart';

class OpenAIService {
  static const String _baseUrl = 'https://api.openai.com/v1';
  static const String _model = 'gpt-4o';

  Future<MealAnalysisResult> analyzeMealImage(File imageFile) async {
    try {
      // Resmi base64'e çevir
      final imageBytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(imageBytes);
      final imageExtension = path.extension(imageFile.path).substring(1);

      // OpenAI Vision API çağrısı
      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${EnvConfig.openAiKey}',
        },
        body: jsonEncode({
          'model': _model,
          'messages': [
            {
              'role': 'user',
              'content': [
                {
                  'type': 'text',
                  'text':
                      '''Bu fotoğraftaki yemekleri analiz et ve aşağıdaki JSON formatında döndür. 
Her yemeğin adı, miktarı (ör: "1 adet", "200g", "1 porsiyon"), boyutu (Küçük/Orta/Büyük), tahmini kalorisi, protein (gram) ve karbonhidrat (gram) değerleri olmalı.

Format:
{
  "title": "Öğün başlığı (ör: Meyve Tabağı, Kahvaltı Tabağı)",
  "description": "Kısa açıklama",
  "items": [
    {
      "name": "Yemek adı",
      "amount": "Miktar",
      "size": "Küçük/Orta/Büyük",
      "calories": sayı,
      "protein": sayı (gram cinsinden, ondalıklı olabilir),
      "carbs": sayı (gram cinsinden, ondalıklı olabilir)
    }
  ]
}

Örnek: 100g tavuk göğsü için yaklaşık 165 kalori, 31g protein, 0g karbonhidrat.
Örnek: 1 orta elma için yaklaşık 95 kalori, 0.5g protein, 25g karbonhidrat.

Sadece JSON döndür, başka açıklama yapma. Türkçe karakterler kullanabilirsin. Protein ve karbonhidrat değerlerini gram cinsinden ver.''',
                },
                {
                  'type': 'image_url',
                  'image_url': {
                    'url': 'data:image/$imageExtension;base64,$base64Image',
                  },
                },
              ],
            },
          ],
          'max_tokens': 1000,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception(
          'OpenAI API hatası: ${response.statusCode} - ${response.body}',
        );
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final content = data['choices']?[0]?['message']?['content'] as String?;

      if (content == null) {
        throw Exception('OpenAI yanıtı boş');
      }

      // JSON'u parse et
      final jsonContent = _extractJson(content);
      final mealData = jsonDecode(jsonContent) as Map<String, dynamic>;

      return MealAnalysisResult.fromJson(mealData);
    } catch (e) {
      throw Exception('Yemek analizi başarısız: $e');
    }
  }

  String _extractJson(String content) {
    // JSON bloğunu bul (```json ... ``` veya sadece {...})
    final jsonMatch = RegExp(
      r'```json\s*(\{.*?\})\s*```',
      dotAll: true,
    ).firstMatch(content);
    if (jsonMatch != null) {
      return jsonMatch.group(1)!;
    }

    final braceMatch = RegExp(r'\{.*\}', dotAll: true).firstMatch(content);
    if (braceMatch != null) {
      return braceMatch.group(0)!;
    }

    return content;
  }

  Future<String> chatWithAssistant({
    required String userMessage,
    required List<Map<String, dynamic>> conversationHistory,
    List<Map<String, dynamic>>? recentMeals,
    Map<String, dynamic>? userGoals,
    Map<String, dynamic>? selectedMeal,
    String? languageCode,
  }) async {
    try {
      final messages = <Map<String, dynamic>>[];

      // Dil koduna göre sistem mesajı oluştur
      final language = languageCode ?? 'tr';
      final systemPrompt = _getSystemPrompt(language, userGoals, recentMeals, selectedMeal);

      messages.add({'role': 'system', 'content': systemPrompt});

      // Konuşma geçmişini ekle (son 10 mesaj)
      final historyToInclude = conversationHistory.length > 10
          ? conversationHistory.sublist(conversationHistory.length - 10)
          : conversationHistory;

      for (final msg in historyToInclude) {
        messages.add({
          'role': msg['role'] as String,
          'content': msg['content'] as String,
        });
      }

      // Kullanıcının yeni mesajını ekle
      messages.add({'role': 'user', 'content': userMessage});

      // OpenAI API çağrısı
      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${EnvConfig.openAiKey}',
        },
        body: jsonEncode({
          'model': _model,
          'messages': messages,
          'max_tokens': 500,
          'temperature': 0.7,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception(
          'OpenAI API hatası: ${response.statusCode} - ${response.body}',
        );
      }

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final content = data['choices']?[0]?['message']?['content'] as String?;

      if (content == null || content.isEmpty) {
        throw Exception('OpenAI yanıtı boş');
      }

      return content.trim();
    } catch (e) {
      throw Exception('AI asistan hatası: $e');
    }
  }

  String _getSystemPrompt(
    String languageCode,
    Map<String, dynamic>? userGoals,
    List<Map<String, dynamic>>? recentMeals,
    Map<String, dynamic>? selectedMeal,
  ) {
    final languagePrompts = {
      'tr': {
        'role': 'Sen bir profesyonel diyetisyen asistanısın. Kullanıcıya sağlıklı beslenme konusunda yardımcı oluyorsun.',
        'goals': 'Kullanıcının bilgileri:',
        'noGoals': 'Hedefler henüz ayarlanmamış',
        'recentMeals': 'Son öğünler:',
        'noMeals': 'Henüz öğün kaydı yok.',
        'selectedMeal': 'Kullanıcı şu anda bu öğün hakkında soru soruyor:',
        'tasks': 'Görevin:',
        'task1': 'Kullanıcının sorularını yanıtlamak',
        'task2': 'Öğünlerini analiz etmek ve öneriler sunmak',
        'task3': 'Beslenme hedeflerine ulaşmasına yardımcı olmak',
        'task4': 'Sağlıklı beslenme konusunda bilgilendirmek',
        'task5': 'Türkçe, samimi ve destekleyici bir dil kullanmak',
        'task6': 'Kısa ve öz cevaplar vermek (maksimum 200 kelime)',
      },
      'en': {
        'role': 'You are a professional nutritionist assistant. You help users with healthy eating.',
        'goals': 'User information:',
        'noGoals': 'Goals not set yet',
        'recentMeals': 'Recent meals:',
        'noMeals': 'No meal records yet.',
        'selectedMeal': 'The user is currently asking about this meal:',
        'tasks': 'Your tasks:',
        'task1': 'Answer user questions',
        'task2': 'Analyze meals and provide recommendations',
        'task3': 'Help achieve nutrition goals',
        'task4': 'Provide information about healthy eating',
        'task5': 'Use English, friendly and supportive language',
        'task6': 'Give short and concise answers (maximum 200 words)',
      },
      'de': {
        'role': 'Du bist ein professioneller Ernährungsberater-Assistent. Du hilfst Benutzern bei gesunder Ernährung.',
        'goals': 'Benutzerinformationen:',
        'noGoals': 'Ziele noch nicht festgelegt',
        'recentMeals': 'Letzte Mahlzeiten:',
        'noMeals': 'Noch keine Mahlzeitenaufzeichnungen.',
        'selectedMeal': 'Der Benutzer fragt derzeit nach dieser Mahlzeit:',
        'tasks': 'Deine Aufgaben:',
        'task1': 'Benutzerfragen beantworten',
        'task2': 'Mahlzeiten analysieren und Empfehlungen geben',
        'task3': 'Helfen, Ernährungsziele zu erreichen',
        'task4': 'Informationen über gesunde Ernährung geben',
        'task5': 'Deutsch verwenden, freundliche und unterstützende Sprache',
        'task6': 'Kurze und prägnante Antworten geben (maximal 200 Wörter)',
      },
      'it': {
        'role': 'Sei un assistente nutrizionista professionale. Aiuti gli utenti con un\'alimentazione sana.',
        'goals': 'Informazioni utente:',
        'noGoals': 'Obiettivi non ancora impostati',
        'recentMeals': 'Pasti recenti:',
        'noMeals': 'Nessun record di pasti ancora.',
        'selectedMeal': 'L\'utente sta attualmente chiedendo di questo pasto:',
        'tasks': 'I tuoi compiti:',
        'task1': 'Rispondere alle domande degli utenti',
        'task2': 'Analizzare i pasti e fornire raccomandazioni',
        'task3': 'Aiutare a raggiungere gli obiettivi nutrizionali',
        'task4': 'Fornire informazioni sull\'alimentazione sana',
        'task5': 'Usare italiano, linguaggio amichevole e di supporto',
        'task6': 'Dare risposte brevi e concise (massimo 200 parole)',
      },
      'fr': {
        'role': 'Tu es un assistant nutritionniste professionnel. Tu aides les utilisateurs avec une alimentation saine.',
        'goals': 'Informations utilisateur:',
        'noGoals': 'Objectifs pas encore définis',
        'recentMeals': 'Repas récents:',
        'noMeals': 'Aucun enregistrement de repas pour le moment.',
        'selectedMeal': 'L\'utilisateur demande actuellement à propos de ce repas:',
        'tasks': 'Tes tâches:',
        'task1': 'Répondre aux questions des utilisateurs',
        'task2': 'Analyser les repas et fournir des recommandations',
        'task3': 'Aider à atteindre les objectifs nutritionnels',
        'task4': 'Fournir des informations sur l\'alimentation saine',
        'task5': 'Utiliser le français, langage amical et encourageant',
        'task6': 'Donner des réponses courtes et concises (maximum 200 mots)',
      },
    };

    final prompts = languagePrompts[languageCode] ?? languagePrompts['en']!;
    
    return '''${prompts['role']}

${prompts['goals']}
${userGoals != null ? '- Daily calorie goal: ${userGoals['calorieGoal']} kcal\n- Daily protein goal: ${userGoals['proteinGoal']} g\n- Daily carbohydrate goal: ${userGoals['carbsGoal']} g\n- Activity level: ${userGoals['activityLevel']}' : '- ${prompts['noGoals']}'}

${recentMeals != null && recentMeals.isNotEmpty ? '${prompts['recentMeals']}\n${recentMeals.map((meal) => '- ${meal['title']} (${meal['totalCalories']} kcal, ${meal['totalProtein']}g protein, ${meal['totalCarbs']}g carbs) - ${meal['timestamp']}').join('\n')}' : '${prompts['noMeals']}'}

${selectedMeal != null ? '\n${prompts['selectedMeal']}\n- Title: ${selectedMeal['title']}\n- Description: ${selectedMeal['description']}\n- Calories: ${selectedMeal['totalCalories']} kcal\n- Protein: ${selectedMeal['totalProtein']} g\n- Carbohydrates: ${selectedMeal['totalCarbs']} g\n- Date: ${selectedMeal['timestamp']}\n- Content:\n${(selectedMeal['items'] as List).map((item) => '  • ${item['name']} (${item['amount']}, ${item['size']}) - ${item['calories']} kcal, ${item['protein']}g protein, ${item['carbs']}g carbs').join('\n')}' : ''}

${prompts['tasks']}
- ${prompts['task1']}
- ${prompts['task2']}
- ${prompts['task3']}
- ${prompts['task4']}
- ${prompts['task5']}
- ${prompts['task6']}''';
  }
}

class MealAnalysisResult {
  MealAnalysisResult({
    required this.title,
    required this.description,
    required this.items,
  });

  final String title;
  final String description;
  final List<MealAnalysisItem> items;

  factory MealAnalysisResult.fromJson(Map<String, dynamic> json) {
    return MealAnalysisResult(
      title: json['title'] as String? ?? 'Öğün',
      description: json['description'] as String? ?? '',
      items:
          (json['items'] as List<dynamic>?)
              ?.map((e) => MealAnalysisItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  int get totalCalories => items.fold(0, (sum, item) => sum + item.calories);

  double get totalProtein => items.fold(0.0, (sum, item) => sum + item.protein);

  double get totalCarbs => items.fold(0.0, (sum, item) => sum + item.carbs);
}

class MealAnalysisItem {
  MealAnalysisItem({
    required this.name,
    required this.amount,
    required this.size,
    required this.calories,
    this.protein = 0.0,
    this.carbs = 0.0,
  });

  final String name;
  final String amount;
  final String size;
  final int calories;
  final double protein; // gram cinsinden
  final double carbs; // gram cinsinden

  factory MealAnalysisItem.fromJson(Map<String, dynamic> json) {
    return MealAnalysisItem(
      name: json['name'] as String? ?? '',
      amount: json['amount'] as String? ?? '',
      size: json['size'] as String? ?? 'Orta',
      calories: (json['calories'] as num?)?.toInt() ?? 0,
      protein: (json['protein'] as num?)?.toDouble() ?? 0.0,
      carbs: (json['carbs'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
