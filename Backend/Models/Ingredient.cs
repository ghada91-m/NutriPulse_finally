namespace NutriPulse.Models;

public sealed class Ingredient
{
    public int Id { get; set; }
    public string Name { get; set; } = string.Empty;

    // Optional barcode for supermarket-style product lookup
    public string? Barcode { get; set; }

    // Nutritional values per 100 g
    public decimal ProteinPer100g { get; set; }
    public decimal CarbsPer100g { get; set; }

    public ICollection<MealIngredient> MealIngredients { get; set; } = [];
}
