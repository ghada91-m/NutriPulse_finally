using System.ComponentModel.DataAnnotations;

namespace NutriPulse.Contracts.DailyLog;

public sealed class UpdateDailyActivityRequest
{
    [Range(0, 100)]
    public int WaterCups { get; init; }

    [Range(0, 100_000)]
    public int Steps { get; init; }

    [Range(0, 24)]
    public decimal SleepHours { get; init; }
}
