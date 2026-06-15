class HealthScoreModel {
  final int score;
  final String status;
  final int bmiScore;
  final int calorieScore;
  final int hydrationScore;
  final int activityScore;
  final int sleepScore;

  const HealthScoreModel({
    required this.score,
    required this.status,
    required this.bmiScore,
    required this.calorieScore,
    required this.hydrationScore,
    required this.activityScore,
    required this.sleepScore,
  });

  factory HealthScoreModel.fromJson(Map<String, dynamic> j) => HealthScoreModel(
        score: (j['score'] as num?)?.toInt() ?? 0,
        status: j['status'] as String? ?? '',
        bmiScore: (j['bmiScore'] as num?)?.toInt() ?? 0,
        calorieScore: (j['calorieScore'] as num?)?.toInt() ?? 0,
        hydrationScore: (j['hydrationScore'] as num?)?.toInt() ?? 0,
        activityScore: (j['activityScore'] as num?)?.toInt() ?? 0,
        sleepScore: (j['sleepScore'] as num?)?.toInt() ?? 0,
      );
}
