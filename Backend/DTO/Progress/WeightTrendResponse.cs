namespace NutriPulse.Contracts.Progress;

public sealed class WeightTrendResponse
{
    public string Period { get; init; } = string.Empty;        // "weekly" | "monthly" | "yearly"
    public IReadOnlyList<WeightDataPoint> DataPoints { get; init; } = [];
    public string Note { get; init; } = string.Empty;
}

public sealed class WeightDataPoint
{
    public DateOnly Date { get; init; }
    public decimal WeightKg { get; init; }
}
