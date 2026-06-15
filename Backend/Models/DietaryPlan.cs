using NutriPulse.Enums;

namespace NutriPulse.Models;

public sealed class DietaryPlan
{
    public int Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public Goal Goal { get; set; }
    public int CaloriesMin { get; set; }
    public int CaloriesMax { get; set; }

    public ICollection<PlanMeal> Meals { get; set; } = [];
    public ICollection<UserDietaryPlan> UserAssignments { get; set; } = [];
}
