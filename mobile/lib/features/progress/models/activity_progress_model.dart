class ActivityProgressModel {
  final int days;
  final int dailyGoalSteps;
  final double avgDailySteps;
  final int totalSteps;
  final int goalAchievementPercent;
  final int daysGoalMet;

  const ActivityProgressModel({
    required this.days,
    required this.dailyGoalSteps,
    required this.avgDailySteps,
    required this.totalSteps,
    required this.goalAchievementPercent,
    required this.daysGoalMet,
  });

  factory ActivityProgressModel.fromJson(Map<String, dynamic> j) => ActivityProgressModel(
        days: (j['days'] as num?)?.toInt() ?? 0,
        dailyGoalSteps: (j['dailyGoalSteps'] as num?)?.toInt() ?? 10000,
        avgDailySteps: (j['avgDailySteps'] as num?)?.toDouble() ?? 0,
        totalSteps: (j['totalSteps'] as num?)?.toInt() ?? 0,
        goalAchievementPercent: (j['goalAchievementPercent'] as num?)?.toInt() ?? 0,
        daysGoalMet: (j['daysGoalMet'] as num?)?.toInt() ?? 0,
      );
}
