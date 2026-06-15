namespace NutriPulse.Contracts.Progress;

public sealed class HealthScoreResponse
{
    public int Score { get; init; }            // 0–100
    public string Status { get; init; } = string.Empty;  // "Excellent" | "Good" | "Needs Improvement"
    public int BmiScore { get; init; }         // 0–20
    public int CalorieScore { get; init; }     // 0–20
    public int HydrationScore { get; init; }   // 0–20
    public int ActivityScore { get; init; }    // 0–20
    public int SleepScore { get; init; }       // 0–20
}
