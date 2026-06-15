using NutriPulse.Enums;
using NutriPulse.Models;

namespace NutriPulse.Common;

public static class NutritionCalculator
{
    // Mifflin-St Jeor Equation; returns null if profile is incomplete.
    public static decimal? CalculateBmr(ApplicationUser user)
    {
        ArgumentNullException.ThrowIfNull(user);

        return CalculateBmr(user.Gender, user.WeightKg, user.HeightCm, user.Age);
    }

    public static decimal? CalculateBmr(Gender? gender, decimal? weightKg, decimal? heightCm, int age)
    {
        if (gender is null || weightKg is null || heightCm is null)
            return null;

        var baseCalories = (10m * weightKg.Value)
                         + (6.25m * heightCm.Value)
                         - (5m * age);

        return gender == Gender.Male ? baseCalories + 5m : baseCalories - 161m;
    }

    public static (decimal? Calories, string? Note) GetCalorieGoal(decimal? bmr, Goal? goal)
    {
        if (bmr is null || goal is null) return (null, null);

        return goal switch
        {
            Goal.WeightLoss => (bmr.Value - 500m,
                "Eating ~500 calories below your BMR supports gradual weight loss."),
            Goal.Maintenance => (bmr.Value,
                "Eating at your BMR maintains your current weight with minimal activity."),
            Goal.WeightGain => (bmr.Value + 300m,
                "Eating ~300 calories above your BMR supports lean weight gain."),
            _ => (null, null)
        };
    }
}
