namespace NutriPulse.Contracts.Progress;

public sealed class HealthStatusResponse
{
    public decimal? Bmi { get; init; }                   // null when profile is incomplete
    public string? Classification { get; init; }          // "Underweight" | "Healthy" | "Overweight" | "Obese"
    public decimal HealthyBmiMin { get; init; } = 18.5m;
    public decimal HealthyBmiMax { get; init; } = 24.9m;
}
