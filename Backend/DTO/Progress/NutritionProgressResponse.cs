namespace NutriPulse.Contracts.Progress;

public sealed class NutritionProgressResponse
{
    public int Days { get; init; }
    public decimal TargetCalories { get; init; }          // 0 when profile is incomplete
    public decimal AvgDailyCalories { get; init; }
    public int CalorieAchievementPercent { get; init; }   // (avg / target) × 100, capped at 100
    public decimal AvgProteinG { get; init; }
    public decimal AvgCarbsG { get; init; }
}
