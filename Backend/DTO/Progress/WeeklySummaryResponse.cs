namespace NutriPulse.Contracts.Progress;

public sealed class WeeklySummaryResponse
{
    public int MealLoggingStreak { get; init; }   // consecutive days ending today with ≥ 1 meal
    public int HydrationGoalDays { get; init; }   // days where waterCups ≥ 8 (out of last 7)
    public decimal AvgDailyCalories { get; init; }
    public decimal AvgDailySteps { get; init; }
    public decimal AvgSleepHours { get; init; }
    public int WeeklyScore { get; init; }         // 0–100 composite
}
