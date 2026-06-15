using NutriPulse.Models;

namespace NutriPulse.Services;

public interface IDietaryPlanService
{
    Task AssignPlanAsync(ApplicationUser user, decimal? suggestedCalories);
    Task AssignSpecificPlanAsync(ApplicationUser user, int planId);
}
