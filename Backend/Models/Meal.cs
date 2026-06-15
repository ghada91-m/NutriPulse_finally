namespace NutriPulse.Models;

public sealed class Meal
{
    public int Id { get; set; }
    public int DailyLogId { get; set; }
    public string Name { get; set; } = string.Empty;

    public DailyLog DailyLog { get; set; } = null!;
    public ICollection<MealIngredient> MealIngredients { get; set; } = [];
}
