namespace NutriPulse.Contracts.Progress;

public sealed class HydrationProgressResponse
{
    public int Days { get; init; }
    public int DailyGoalCups { get; init; }           // fixed at 8
    public decimal AvgDailyCups { get; init; }
    public int GoalAchievementPercent { get; init; }  // (avg / 8) × 100, capped at 100
    public int DaysGoalMet { get; init; }             // days where waterCups ≥ 8
}
