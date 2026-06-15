class DietaryPlanSummary {
  final int id;
  final String name;
  final String description;
  final String goal;
  final int caloriesMin;
  final int caloriesMax;

  const DietaryPlanSummary({
    required this.id,
    required this.name,
    required this.description,
    required this.goal,
    required this.caloriesMin,
    required this.caloriesMax,
  });

  factory DietaryPlanSummary.fromJson(Map<String, dynamic> json) =>
      DietaryPlanSummary(
        id: json['id'] as int,
        name: json['name'] as String,
        description: json['description'] as String,
        goal: json['goal'] as String,
        caloriesMin: json['caloriesMin'] as int,
        caloriesMax: json['caloriesMax'] as int,
      );
}

class PlanMealDto {
  final String mealType;
  final String name;
  final String description;
  final int estimatedCalories;
  final double estimatedProteinG;
  final double estimatedCarbsG;

  const PlanMealDto({
    required this.mealType,
    required this.name,
    required this.description,
    required this.estimatedCalories,
    required this.estimatedProteinG,
    required this.estimatedCarbsG,
  });

  factory PlanMealDto.fromJson(Map<String, dynamic> json) => PlanMealDto(
        mealType: json['mealType'] as String,
        name: json['name'] as String,
        description: json['description'] as String,
        estimatedCalories: json['estimatedCalories'] as int,
        estimatedProteinG: (json['estimatedProteinG'] as num).toDouble(),
        estimatedCarbsG: (json['estimatedCarbsG'] as num).toDouble(),
      );
}

class DayPlanDto {
  final String day;
  final List<PlanMealDto> meals;

  const DayPlanDto({required this.day, required this.meals});

  factory DayPlanDto.fromJson(Map<String, dynamic> json) => DayPlanDto(
        day: json['day'] as String,
        meals: (json['meals'] as List)
            .map((m) => PlanMealDto.fromJson(m as Map<String, dynamic>))
            .toList(),
      );
}

class MyPlanResponse {
  final int planId;
  final String name;
  final String description;
  final String goal;
  final int caloriesMin;
  final int caloriesMax;
  final DateTime? assignedAt;
  final List<DayPlanDto> weeklySchedule;

  const MyPlanResponse({
    required this.planId,
    required this.name,
    required this.description,
    required this.goal,
    required this.caloriesMin,
    required this.caloriesMax,
    this.assignedAt,
    required this.weeklySchedule,
  });

  factory MyPlanResponse.fromJson(Map<String, dynamic> json) {
    DateTime? assigned;
    final raw = json['assignedAt'];
    if (raw != null) {
      final parsed = DateTime.tryParse(raw as String);
      // year 1 means DateTime.MinValue from plan detail endpoint — ignore it
      if (parsed != null && parsed.year > 1) assigned = parsed;
    }
    return MyPlanResponse(
      planId: json['planId'] as int,
      name: json['name'] as String,
      description: json['description'] as String,
      goal: json['goal'] as String,
      caloriesMin: json['caloriesMin'] as int,
      caloriesMax: json['caloriesMax'] as int,
      assignedAt: assigned,
      weeklySchedule: (json['weeklySchedule'] as List)
          .map((d) => DayPlanDto.fromJson(d as Map<String, dynamic>))
          .toList(),
    );
  }
}
