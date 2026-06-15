using NutriPulse.Enums;

namespace NutriPulse.Contracts.Profile;

public sealed class ProfileResponse
{
    public string UserName { get; init; } = string.Empty;
    public string Email { get; init; } = string.Empty;
    public int Age { get; init; }
    public Gender? Gender { get; init; }
    public decimal? WeightKg { get; init; }
    public decimal? HeightCm { get; init; }
    public Goal? Goal { get; init; }

    // null when profile is incomplete (missing Gender/Weight/Height)
    public decimal? Bmr { get; init; }

    public decimal? SuggestedCalories { get; init; }
    public string? CalorieGoalNote { get; init; }
}
