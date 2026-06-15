namespace NutriPulse.Contracts.Progress;

public sealed class GoalProgressResponse
{
    public string? Goal { get; init; }             // "WeightLoss" | "Maintenance" | "WeightGain" | null
    public decimal? CurrentWeightKg { get; init; }
    public decimal? TargetWeightKg { get; init; }  // derived from healthy BMI midpoint, not user-entered
    public decimal? RemainingKg { get; init; }     // positive = need to lose, negative = need to gain
    public int CompletionPercent { get; init; }    // 0–100
}
