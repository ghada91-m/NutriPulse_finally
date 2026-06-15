using Microsoft.AspNetCore.Identity;
using NutriPulse.Enums;

namespace NutriPulse.Models;

public sealed class ApplicationUser : IdentityUser
{
    public int Age { get; set; }
    public string? PasswordResetCode { get; set; }
    public DateTime? PasswordResetCodeExpiresAtUtc { get; set; }

    // Health profile — filled during profile setup, nullable until set
    public Gender? Gender { get; set; }
    public decimal? WeightKg { get; set; }
    public decimal? HeightCm { get; set; }
    public Goal? Goal { get; set; }

    public ICollection<DailyLog> DailyLogs { get; set; } = [];
    public UserDietaryPlan? AssignedPlan { get; set; }
}
