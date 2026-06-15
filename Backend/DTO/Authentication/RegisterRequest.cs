using System.ComponentModel.DataAnnotations;
using NutriPulse.Enums;

namespace NutriPulse.Contracts.Authentication;

public sealed class RegisterRequest
{
    [Required]
    [MinLength(3)]
    public string UserName { get; init; } = string.Empty;

    [Required]
    [EmailAddress]
    public string Email { get; init; } = string.Empty;

    [Required]
    [MinLength(8)]
    public string Password { get; init; } = string.Empty;

    [Range(0, 150)]
    public int Age { get; init; }

    public Gender? Gender { get; init; }

    [Range(1, 500)]
    public decimal? WeightKg { get; init; }

    [Range(1, 300)]
    public decimal? HeightCm { get; init; }

    public Goal? Goal { get; init; }
}
