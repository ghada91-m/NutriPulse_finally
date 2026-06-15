class HomeMeal {
  final int id;
  final String name;
  final double proteinG;
  final double carbsG;

  const HomeMeal({
    required this.id,
    required this.name,
    required this.proteinG,
    required this.carbsG,
  });

  int get calories => ((proteinG + carbsG) * 4).round();

  factory HomeMeal.fromJson(Map<String, dynamic> json) => HomeMeal(
        id: json['id'] as int,
        name: json['name'] as String,
        proteinG: (json['proteinG'] as num).toDouble(),
        carbsG: (json['carbsG'] as num).toDouble(),
      );
}

class HomeData {
  final int waterCups;
  final int steps;
  final double sleepHours;
  final double totalProteinG;
  final double totalCarbsG;
  final int totalCalories;
  final List<HomeMeal> meals;

  const HomeData({
    required this.waterCups,
    required this.steps,
    required this.sleepHours,
    required this.totalProteinG,
    required this.totalCarbsG,
    required this.totalCalories,
    required this.meals,
  });

  factory HomeData.fromJson(Map<String, dynamic> json) => HomeData(
        waterCups: (json['waterCups'] as num?)?.toInt() ?? 0,
        steps: (json['steps'] as num?)?.toInt() ?? 0,
        sleepHours: (json['sleepHours'] as num?)?.toDouble() ?? 0.0,
        totalProteinG: (json['totalProteinG'] as num?)?.toDouble() ?? 0.0,
        totalCarbsG: (json['totalCarbsG'] as num?)?.toDouble() ?? 0.0,
        totalCalories:
            (json['totalCaloriesFromMeals'] as num?)?.toInt() ?? 0,
        meals: (json['meals'] as List<dynamic>?)
                ?.map((m) => HomeMeal.fromJson(m as Map<String, dynamic>))
                .toList() ??
            [],
      );

  HomeData copyWith({
    int? waterCups,
    int? steps,
    double? sleepHours,
    double? totalProteinG,
    double? totalCarbsG,
    int? totalCalories,
    List<HomeMeal>? meals,
  }) =>
      HomeData(
        waterCups: waterCups ?? this.waterCups,
        steps: steps ?? this.steps,
        sleepHours: sleepHours ?? this.sleepHours,
        totalProteinG: totalProteinG ?? this.totalProteinG,
        totalCarbsG: totalCarbsG ?? this.totalCarbsG,
        totalCalories: totalCalories ?? this.totalCalories,
        meals: meals ?? this.meals,
      );
}
