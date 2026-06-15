using System.ComponentModel.DataAnnotations;

namespace NutriPulse.Contracts.Admin;

public sealed class AdminUpdateUserRequest
{
    [Required]
    [MinLength(3)]
    public string UserName { get; init; } = string.Empty;

    [Required]
    [EmailAddress]
    public string Email { get; init; } = string.Empty;

    [Range(0, 150)]
    public int Age { get; init; }

    public string? Gender { get; init; }
    public string? Goal { get; init; }

    [Range(1, 500)]
    public decimal? WeightKg { get; init; }

    [Range(1, 300)]
    public decimal? HeightCm { get; init; }
}
