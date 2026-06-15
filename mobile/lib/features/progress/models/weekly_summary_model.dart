class WeeklySummaryModel {
  final int mealLoggingStreak;
  final int hydrationGoalDays;
  final double avgDailyCalories;
  final double avgDailySteps;
  final double avgSleepHours;
  final int weeklyScore;

  const WeeklySummaryModel({
    required this.mealLoggingStreak,
    required this.hydrationGoalDays,
    required this.avgDailyCalories,
    required this.avgDailySteps,
    required this.avgSleepHours,
    required this.weeklyScore,
  });

  factory WeeklySummaryModel.fromJson(Map<String, dynamic> j) => WeeklySummaryModel(
        mealLoggingStreak: (j['mealLoggingStreak'] as num?)?.toInt() ?? 0,
        hydrationGoalDays: (j['hydrationGoalDays'] as num?)?.toInt() ?? 0,
        avgDailyCalories: (j['avgDailyCalories'] as num?)?.toDouble() ?? 0,
        avgDailySteps: (j['avgDailySteps'] as num?)?.toDouble() ?? 0,
        avgSleepHours: (j['avgSleepHours'] as num?)?.toDouble() ?? 0,
        weeklyScore: (j['weeklyScore'] as num?)?.toInt() ?? 0,
      );
}
