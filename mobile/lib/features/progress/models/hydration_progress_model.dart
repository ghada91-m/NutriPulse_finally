class HydrationProgressModel {
  final int days;
  final int dailyGoalCups;
  final double avgDailyCups;
  final int goalAchievementPercent;
  final int daysGoalMet;

  const HydrationProgressModel({
    required this.days,
    required this.dailyGoalCups,
    required this.avgDailyCups,
    required this.goalAchievementPercent,
    required this.daysGoalMet,
  });

  factory HydrationProgressModel.fromJson(Map<String, dynamic> j) => HydrationProgressModel(
        days: (j['days'] as num?)?.toInt() ?? 0,
        dailyGoalCups: (j['dailyGoalCups'] as num?)?.toInt() ?? 8,
        avgDailyCups: (j['avgDailyCups'] as num?)?.toDouble() ?? 0,
        goalAchievementPercent: (j['goalAchievementPercent'] as num?)?.toInt() ?? 0,
        daysGoalMet: (j['daysGoalMet'] as num?)?.toInt() ?? 0,
      );
}
