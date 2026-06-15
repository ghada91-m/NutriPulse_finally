namespace NutriPulse.Models;

public sealed class DailyLog
{
    public int Id { get; set; }
    public string UserId { get; set; } = string.Empty;
    public DateOnly Date { get; set; }

    public int WaterCups { get; set; }
    public int Steps { get; set; }
    public decimal SleepHours { get; set; }

    public ApplicationUser User { get; set; } = null!;
    public ICollection<Meal> Meals { get; set; } = [];
}
