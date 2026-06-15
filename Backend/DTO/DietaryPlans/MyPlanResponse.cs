namespace NutriPulse.Contracts.DietaryPlans;

public sealed class MyPlanResponse
{
    public int PlanId { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public string Goal { get; set; } = string.Empty;
    public int CaloriesMin { get; set; }
    public int CaloriesMax { get; set; }
    public DateTime AssignedAt { get; set; }
    public List<DayPlanDto> WeeklySchedule { get; set; } = [];
}

public sealed class DayPlanDto
{
    public string Day { get; set; } = string.Empty;
    public List<PlanMealDto> Meals { get; set; } = [];
}

public sealed class PlanMealDto
{
    public string MealType { get; set; } = string.Empty;
    public string Name { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public int EstimatedCalories { get; set; }
    public decimal EstimatedProteinG { get; set; }
    public decimal EstimatedCarbsG { get; set; }
}
