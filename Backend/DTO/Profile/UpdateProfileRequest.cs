using System.ComponentModel.DataAnnotations;
using NutriPulse.Enums;

namespace NutriPulse.Contracts.Profile;

public sealed class UpdateProfileRequest
{
    [Required]
    public Gender Gender { get; init; }

    [Range(0, 150)]
    public int Age { get; init; }

    [Required]
    [Range(1, 500)]
    public decimal WeightKg { get; init; }

    [Required]
    [Range(1, 300)]
    public decimal HeightCm { get; init; }

    [Required]
    public Goal Goal { get; init; }
}
