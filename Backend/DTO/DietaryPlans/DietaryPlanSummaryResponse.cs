namespace NutriPulse.Contracts.DietaryPlans;

public sealed class DietaryPlanSummaryResponse
{
    public int Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public string Goal { get; set; } = string.Empty;
    public int CaloriesMin { get; set; }
    public int CaloriesMax { get; set; }
}
