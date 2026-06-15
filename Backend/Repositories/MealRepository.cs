using Microsoft.EntityFrameworkCore;
using NutriPulse.Common;
using NutriPulse.Contracts.Meals;
using NutriPulse.Data;
using NutriPulse.Models;

namespace NutriPulse.Repositories;

public sealed class MealRepository(ApplicationDbContext db) : IMealRepository
{
    public async Task<Meal?> GetByIdAsync(int id, string userId) =>
        await db.Meals
            .Include(m => m.DailyLog)
            .Include(m => m.MealIngredients)
                .ThenInclude(mi => mi.Ingredient)
            .FirstOrDefaultAsync(m => m.Id == id && m.DailyLog.UserId == userId);

    public async Task<ServiceResult<Meal>> UpdateAsync(int id, string userId, UpdateMealRequest request)
    {
        var meal = await db.Meals
            .Include(m => m.DailyLog)
            .Include(m => m.MealIngredients)
            .FirstOrDefaultAsync(m => m.Id == id && m.DailyLog.UserId == userId);

        if (meal is null) return ServiceResult<Meal>.NotFound();

        var ingredientIds = request.Ingredients.Select(i => i.IngredientId).ToList();
        var foundIngredients = await db.Ingredients
            .Where(i => ingredientIds.Contains(i.Id))
            .ToListAsync();

        var missingIds = ingredientIds.Except(foundIngredients.Select(i => i.Id)).ToList();
        if (missingIds.Count > 0)
        {
            return ServiceResult<Meal>.Failure(
                $"Ingredient IDs not found: {string.Join(", ", missingIds)}");
        }

        meal.Name = request.Name;
        meal.MealIngredients.Clear();
        foreach (var item in request.Ingredients)
        {
            meal.MealIngredients.Add(new MealIngredient
            {
                IngredientId = item.IngredientId,
                QuantityGrams = item.QuantityGrams
            });
        }

        await db.SaveChangesAsync();

        await db.Entry(meal)
            .Collection(m => m.MealIngredients)
            .Query()
            .Include(mi => mi.Ingredient)
            .LoadAsync();

        return ServiceResult<Meal>.Success(meal);
    }

    public async Task<bool> DeleteAsync(int id, string userId)
    {
        var meal = await db.Meals
            .Include(m => m.DailyLog)
            .FirstOrDefaultAsync(m => m.Id == id && m.DailyLog.UserId == userId);

        if (meal is null) return false;

        db.Meals.Remove(meal);
        await db.SaveChangesAsync();

        return true;
    }

    public async Task<IReadOnlyList<Meal>> GetMealsByUserAndDateAsync(string userId, DateOnly date) =>
        await db.Meals
            .Include(m => m.DailyLog)
            .Include(m => m.MealIngredients)
                .ThenInclude(mi => mi.Ingredient)
            .Where(m => m.DailyLog.UserId == userId && m.DailyLog.Date == date)
            .ToListAsync();

    public async Task<Meal?> AdminGetByIdAsync(int id) =>
        await db.Meals
            .Include(m => m.DailyLog)
            .Include(m => m.MealIngredients)
                .ThenInclude(mi => mi.Ingredient)
            .FirstOrDefaultAsync(m => m.Id == id);

    public async Task<ServiceResult<Meal>> AdminUpdateAsync(int id, UpdateMealRequest request)
    {
        var meal = await db.Meals
            .Include(m => m.MealIngredients)
            .FirstOrDefaultAsync(m => m.Id == id);

        if (meal is null) return ServiceResult<Meal>.NotFound();

        var ingredientIds = request.Ingredients.Select(i => i.IngredientId).ToList();
        var foundIngredients = await db.Ingredients
            .Where(i => ingredientIds.Contains(i.Id))
            .ToListAsync();

        var missingIds = ingredientIds.Except(foundIngredients.Select(i => i.Id)).ToList();
        if (missingIds.Count > 0)
        {
            return ServiceResult<Meal>.Failure(
                $"Ingredient IDs not found: {string.Join(", ", missingIds)}");
        }

        meal.Name = request.Name;
        meal.MealIngredients.Clear();
        foreach (var item in request.Ingredients)
        {
            meal.MealIngredients.Add(new MealIngredient
            {
                IngredientId = item.IngredientId,
                QuantityGrams = item.QuantityGrams
            });
        }

        await db.SaveChangesAsync();

        await db.Entry(meal)
            .Collection(m => m.MealIngredients)
            .Query()
            .Include(mi => mi.Ingredient)
            .LoadAsync();

        return ServiceResult<Meal>.Success(meal);
    }

    public async Task<bool> AdminDeleteAsync(int id)
    {
        var meal = await db.Meals.FindAsync(id);
        if (meal is null) return false;
        db.Meals.Remove(meal);
        await db.SaveChangesAsync();
        return true;
    }
}
