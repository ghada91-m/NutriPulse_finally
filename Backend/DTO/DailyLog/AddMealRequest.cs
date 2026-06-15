using System.ComponentModel.DataAnnotations;

namespace NutriPulse.Contracts.DailyLog;

public sealed class AddMealRequest
{
    [Required]
    [MinLength(1)]
    public string Name { get; init; } = string.Empty;

    [Required]
    [MinLength(1)]
    public IReadOnlyList<MealIngredientRequest> Ingredients { get; init; } = [];
}

public sealed class MealIngredientRequest
{
    [Required]
    public int IngredientId { get; init; }

    [Required]
    [Range(0.1, 10_000)]
    public decimal QuantityGrams { get; init; }
}
