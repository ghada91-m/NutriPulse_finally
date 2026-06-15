using System.ComponentModel.DataAnnotations;

namespace NutriPulse.Contracts.Meals;

public sealed class UpdateMealRequest
{
    [Required]
    [MinLength(1)]
    public string Name { get; init; } = string.Empty;

    [Required]
    [MinLength(1)]
    public IReadOnlyList<MealIngredientItem> Ingredients { get; init; } = [];
}

public sealed class MealIngredientItem
{
    [Required]
    public int IngredientId { get; init; }

    [Required]
    [Range(0.1, 10_000)]
    public decimal QuantityGrams { get; init; }
}
