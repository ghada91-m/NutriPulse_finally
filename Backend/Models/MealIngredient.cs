namespace NutriPulse.Models;

public sealed class MealIngredient
{
    public int Id { get; set; }
    public int MealId { get; set; }
    public int IngredientId { get; set; }
    public decimal QuantityGrams { get; set; }

    public Meal Meal { get; set; } = null!;
    public Ingredient Ingredient { get; set; } = null!;
}
