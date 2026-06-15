using Microsoft.EntityFrameworkCore;
using NutriPulse.Common;
using NutriPulse.Contracts.DailyLog;
using NutriPulse.Data;
using NutriPulse.Models;

namespace NutriPulse.Repositories;

public sealed class DailyLogRepository(ApplicationDbContext db) : IDailyLogRepository
{
    public async Task<DailyLog> GetOrCreateAsync(string userId, DateOnly date)
    {
        var log = await QueryLogWithIncludes()
            .FirstOrDefaultAsync(l => l.UserId == userId && l.Date == date);

        if (log is not null) return log;

        log = new DailyLog { UserId = userId, Date = date };
        db.DailyLogs.Add(log);
        await db.SaveChangesAsync();

        return log;
    }

    public async Task<DailyLog> UpdateActivityAsync(string userId, UpdateDailyActivityRequest request)
    {
        var today = DateOnly.FromDateTime(DateTime.UtcNow);
        var log = await GetOrCreateAsync(userId, today);

        log.WaterCups = request.WaterCups;
        log.Steps = request.Steps;
        log.SleepHours = request.SleepHours;

        await db.SaveChangesAsync();

        return log;
    }

    public async Task<ServiceResult<DailyLog>> AddMealAsync(string userId, AddMealRequest request)
    {
        var ingredientIds = request.Ingredients.Select(i => i.IngredientId).ToList();
        var foundIngredients = await db.Ingredients
            .Where(i => ingredientIds.Contains(i.Id))
            .ToListAsync();

        var missingIds = ingredientIds.Except(foundIngredients.Select(i => i.Id)).ToList();
        if (missingIds.Count > 0)
        {
            return ServiceResult<DailyLog>.Failure(
                $"Ingredient IDs not found: {string.Join(", ", missingIds)}");
        }

        var today = DateOnly.FromDateTime(DateTime.UtcNow);
        var log = await GetOrCreateAsync(userId, today);

        db.Meals.Add(new Meal
        {
            DailyLogId = log.Id,
            Name = request.Name,
            MealIngredients = [..request.Ingredients.Select(item => new MealIngredient
            {
                IngredientId = item.IngredientId,
                QuantityGrams = item.QuantityGrams
            })]
        });

        await db.SaveChangesAsync();

        var updated = await QueryLogWithIncludes()
            .FirstAsync(l => l.UserId == userId && l.Date == today);

        return ServiceResult<DailyLog>.Success(updated);
    }

    private IQueryable<DailyLog> QueryLogWithIncludes() =>
        db.DailyLogs
            .Include(l => l.Meals)
                .ThenInclude(m => m.MealIngredients)
                    .ThenInclude(mi => mi.Ingredient);
}
