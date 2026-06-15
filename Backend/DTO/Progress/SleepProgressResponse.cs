namespace NutriPulse.Contracts.Progress;

public sealed class SleepProgressResponse
{
    public int Days { get; init; }
    public decimal AvgSleepHours { get; init; }
    public int QualityScore { get; init; }            // 0–100
    public string QualityLabel { get; init; } = string.Empty;  // "Excellent" | "Good" | "Fair" | "Poor"
    public IReadOnlyList<SleepDataPoint> Trend { get; init; } = [];
}

public sealed class SleepDataPoint
{
    public DateOnly Date { get; init; }
    public decimal Hours { get; init; }
}
