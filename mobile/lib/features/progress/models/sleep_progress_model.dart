class SleepDataPoint {
  final String date;
  final double hours;

  const SleepDataPoint({required this.date, required this.hours});

  factory SleepDataPoint.fromJson(Map<String, dynamic> j) => SleepDataPoint(
        date: j['date'] as String? ?? '',
        hours: (j['hours'] as num?)?.toDouble() ?? 0,
      );
}

class SleepProgressModel {
  final int days;
  final double avgSleepHours;
  final int qualityScore;
  final String qualityLabel;
  final List<SleepDataPoint> trend;

  const SleepProgressModel({
    required this.days,
    required this.avgSleepHours,
    required this.qualityScore,
    required this.qualityLabel,
    required this.trend,
  });

  factory SleepProgressModel.fromJson(Map<String, dynamic> j) => SleepProgressModel(
        days: (j['days'] as num?)?.toInt() ?? 0,
        avgSleepHours: (j['avgSleepHours'] as num?)?.toDouble() ?? 0,
        qualityScore: (j['qualityScore'] as num?)?.toInt() ?? 0,
        qualityLabel: j['qualityLabel'] as String? ?? '',
        trend: (j['trend'] as List<dynamic>? ?? [])
            .map((e) => SleepDataPoint.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
