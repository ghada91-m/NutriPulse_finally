class NutritionProgressModel {
  final int days;
  final double targetCalories;
  final double avgDailyCalories;
  final int calorieAchievementPercent;
  final double avgProteinG;
  final double avgCarbsG;

  const NutritionProgressModel({
    required this.days,
    required this.targetCalories,
    required this.avgDailyCalories,
    required this.calorieAchievementPercent,
    required this.avgProteinG,
    required this.avgCarbsG,
  });

  factory NutritionProgressModel.fromJson(Map<String, dynamic> j) => NutritionProgressModel(
        days: (j['days'] as num?)?.toInt() ?? 0,
        targetCalories: (j['targetCalories'] as num?)?.toDouble() ?? 0,
        avgDailyCalories: (j['avgDailyCalories'] as num?)?.toDouble() ?? 0,
        calorieAchievementPercent: (j['calorieAchievementPercent'] as num?)?.toInt() ?? 0,
        avgProteinG: (j['avgProteinG'] as num?)?.toDouble() ?? 0,
        avgCarbsG: (j['avgCarbsG'] as num?)?.toDouble() ?? 0,
      );
}
