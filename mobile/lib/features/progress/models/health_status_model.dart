class HealthStatusModel {
  final double? bmi;
  final String? classification;
  final double healthyBmiMin;
  final double healthyBmiMax;

  const HealthStatusModel({
    this.bmi,
    this.classification,
    required this.healthyBmiMin,
    required this.healthyBmiMax,
  });

  factory HealthStatusModel.fromJson(Map<String, dynamic> j) => HealthStatusModel(
        bmi: (j['bmi'] as num?)?.toDouble(),
        classification: j['classification'] as String?,
        healthyBmiMin: (j['healthyBmiMin'] as num?)?.toDouble() ?? 18.5,
        healthyBmiMax: (j['healthyBmiMax'] as num?)?.toDouble() ?? 24.9,
      );
}
