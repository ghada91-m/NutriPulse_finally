namespace NutriPulse.Models;

public sealed class UserDietaryPlan
{
    public string UserId { get; set; } = string.Empty;
    public int DietaryPlanId { get; set; }
    public DateTime AssignedAt { get; set; } = DateTime.UtcNow;

    public ApplicationUser User { get; set; } = null!;
    public DietaryPlan DietaryPlan { get; set; } = null!;
}
