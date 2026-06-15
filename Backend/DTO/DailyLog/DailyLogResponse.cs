namespace NutriPulse.Contracts.DailyLog;

public sealed class DailyLogResponse
{
    public DateOnly Date { get; init; }
    public int WaterCups { get; init; }
    public int Steps { get; init; }
    public decimal SleepHours { get; init; }

    public decimal TotalProteinG { get; init; }
    public decimal TotalCarbsG { get; init; }
    public decimal TotalCaloriesFromMeals { get; init; }

    public IReadOnlyList<MealSummary> Meals { get; init; } = [];
}

public sealed class MealSummary
{
    public int Id { get; init; }
    public string Name { get; init; } = string.Empty;
    public decimal ProteinG { get; init; }
    public decimal CarbsG { get; init; }
}
