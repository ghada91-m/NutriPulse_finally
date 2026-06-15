using Microsoft.EntityFrameworkCore;
using NutriPulse.Data;
using NutriPulse.Models;

namespace NutriPulse.Services;

public sealed class DietaryPlanService(ApplicationDbContext db) : IDietaryPlanService
{
    public async Task AssignPlanAsync(ApplicationUser user, decimal? suggestedCalories)
    {
        if (user.Goal is null || suggestedCalories is null) return;

        var plans = await db.DietaryPlans
            .Where(p => p.Goal == user.Goal)
            .ToListAsync();

        if (plans.Count == 0) return;

        var best = plans.FirstOrDefault(p =>
            suggestedCalories >= p.CaloriesMin && suggestedCalories <= p.CaloriesMax);

        best ??= plans.MinBy(p =>
            Math.Abs(((p.CaloriesMin + p.CaloriesMax) / 2m) - suggestedCalories.Value));

        var existing = await db.UserDietaryPlans.FindAsync(user.Id);
        if (existing is not null) db.UserDietaryPlans.Remove(existing);

        db.UserDietaryPlans.Add(new UserDietaryPlan
        {
            UserId = user.Id,
            DietaryPlanId = best!.Id,
            AssignedAt = DateTime.UtcNow
        });

        await db.SaveChangesAsync();
    }

    public async Task AssignSpecificPlanAsync(ApplicationUser user, int planId)
    {
        var existing = await db.UserDietaryPlans.FindAsync(user.Id);
        if (existing is not null) db.UserDietaryPlans.Remove(existing);

        db.UserDietaryPlans.Add(new UserDietaryPlan
        {
            UserId = user.Id,
            DietaryPlanId = planId,
            AssignedAt = DateTime.UtcNow
        });

        await db.SaveChangesAsync();
    }
}
