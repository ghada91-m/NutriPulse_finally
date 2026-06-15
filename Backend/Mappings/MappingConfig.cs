using Mapster;
using NutriPulse.Contracts.DailyLog;
using NutriPulse.Contracts.Meals;
using NutriPulse.Models;

namespace NutriPulse.Mappings;

public sealed class MappingConfig : IRegister
{
    public void Register(TypeAdapterConfig config)
    {
        // MealIngredient → MealIngredientDetail
        // ProteinG and CarbsG are calculated from the stored per-100g values and quantity
        config.NewConfig<MealIngredient, MealIngredientDetail>()
            .Map(dest => dest.IngredientName,
                 src => src.Ingredient.Name)
            .Map(dest => dest.ProteinG,
                 src => Math.Round(src.Ingredient.ProteinPer100g * src.QuantityGrams / 100m, 1))
            .Map(dest => dest.CarbsG,
                 src => Math.Round(src.Ingredient.CarbsPer100g * src.QuantityGrams / 100m, 1));

        // Meal → MealSummary (used inside the daily log response)
        config.NewConfig<Meal, MealSummary>()
            .Map(dest => dest.ProteinG,
                 src => Math.Round(
                     src.MealIngredients.Sum(mi => mi.Ingredient.ProteinPer100g * mi.QuantityGrams / 100m), 1))
            .Map(dest => dest.CarbsG,
                 src => Math.Round(
                     src.MealIngredients.Sum(mi => mi.Ingredient.CarbsPer100g * mi.QuantityGrams / 100m), 1));

        // Meal → MealDetailResponse (used by the Meals controller)
        config.NewConfig<Meal, MealDetailResponse>()
            .Map(dest => dest.Ingredients, src => src.MealIngredients)
            .Map(dest => dest.TotalProteinG,
                 src => Math.Round(
                     src.MealIngredients.Sum(mi => mi.Ingredient.ProteinPer100g * mi.QuantityGrams / 100m), 1))
            .Map(dest => dest.TotalCarbsG,
                 src => Math.Round(
                     src.MealIngredients.Sum(mi => mi.Ingredient.CarbsPer100g * mi.QuantityGrams / 100m), 1));

        // DailyLog → DailyLogResponse
        // Totals are summed across all meals; calories use 4 kcal per gram of protein or carbs
        config.NewConfig<DailyLog, DailyLogResponse>()
            .Map(dest => dest.TotalProteinG,
                 src => Math.Round(
                     src.Meals.Sum(m =>
                         m.MealIngredients.Sum(mi => mi.Ingredient.ProteinPer100g * mi.QuantityGrams / 100m)), 1))
            .Map(dest => dest.TotalCarbsG,
                 src => Math.Round(
                     src.Meals.Sum(m =>
                         m.MealIngredients.Sum(mi => mi.Ingredient.CarbsPer100g * mi.QuantityGrams / 100m)), 1))
            .Map(dest => dest.TotalCaloriesFromMeals,
                 src => Math.Round(
                     src.Meals.Sum(m =>
                         m.MealIngredients.Sum(mi =>
                             (mi.Ingredient.ProteinPer100g + mi.Ingredient.CarbsPer100g) * mi.QuantityGrams / 100m)) * 4m, 0));
    }
}
