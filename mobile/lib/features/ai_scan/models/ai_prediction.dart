class AiPrediction {
  final String food;
  final String source; // 'ai' | 'memory'
  final double? calories;
  final double? protein;
  final double? carbs;
  final double? fat;

  const AiPrediction({
    required this.food,
    required this.source,
    this.calories,
    this.protein,
    this.carbs,
    this.fat,
  });

  bool get hasNutrition => calories != null;

  /// Display-friendly name: underscores → spaces, title-cased.
  String get displayName {
    return food
        .replaceAll('_', ' ')
        .split(' ')
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');
  }

  factory AiPrediction.fromJson(Map<String, dynamic> json) => AiPrediction(
        food: json['food'] as String,
        source: json['source'] as String? ?? 'ai',
        calories:
            json['calories'] != null ? (json['calories'] as num).toDouble() : null,
        protein:
            json['protein'] != null ? (json['protein'] as num).toDouble() : null,
        carbs: json['carbs'] != null ? (json['carbs'] as num).toDouble() : null,
        fat: json['fat'] != null ? (json['fat'] as num).toDouble() : null,
      );
}
