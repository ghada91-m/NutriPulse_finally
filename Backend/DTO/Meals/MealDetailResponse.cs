namespace NutriPulse.Contracts.Meals;

public sealed class MealDetailResponse
{
    public int Id { get; init; }
    public string Name { get; init; } = string.Empty;
    public decimal TotalProteinG { get; init; }
    public decimal TotalCarbsG { get; init; }
    public IReadOnlyList<MealIngredientDetail> Ingredients { get; init; } = [];
}

public sealed class MealIngredientDetail
{
    public int IngredientId { get; init; }
    public string IngredientName { get; init; } = string.Empty;
    public decimal QuantityGrams { get; init; }
    public decimal ProteinG { get; init; }
    public decimal CarbsG { get; init; }
}
