class GoalProgressModel {
  final String? goal;
  final double? currentWeightKg;
  final double? targetWeightKg;
  final double? remainingKg;
  final int completionPercent;

  const GoalProgressModel({
    this.goal,
    this.currentWeightKg,
    this.targetWeightKg,
    this.remainingKg,
    required this.completionPercent,
  });

  factory GoalProgressModel.fromJson(Map<String, dynamic> j) => GoalProgressModel(
        goal: j['goal'] as String?,
        currentWeightKg: (j['currentWeightKg'] as num?)?.toDouble(),
        targetWeightKg: (j['targetWeightKg'] as num?)?.toDouble(),
        remainingKg: (j['remainingKg'] as num?)?.toDouble(),
        completionPercent: (j['completionPercent'] as num?)?.toInt() ?? 0,
      );
}
