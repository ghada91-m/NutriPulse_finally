namespace NutriPulse.Contracts.Progress;

public sealed class ActivityProgressResponse
{
    public int Days { get; init; }
    public int DailyGoalSteps { get; init; }          // fixed at 10,000
    public decimal AvgDailySteps { get; init; }
    public int TotalSteps { get; init; }              // sum over the queried period
    public int GoalAchievementPercent { get; init; }  // (avg / 10 000) × 100, capped at 100
    public int DaysGoalMet { get; init; }             // days where steps ≥ 10,000
}
