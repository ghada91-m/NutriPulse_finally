using NutriPulse.Enums;

namespace NutriPulse.Models;

public sealed class PlanMeal
{
    public int Id { get; set; }
    public int DietaryPlanId { get; set; }
    public DayOfWeek DayOfWeek { get; set; }
    public MealType MealType { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public int EstimatedCalories { get; set; }
    public decimal EstimatedProteinG { get; set; }
    public decimal EstimatedCarbsG { get; set; }

    public DietaryPlan DietaryPlan { get; set; } = null!;
}
