using System.ComponentModel.DataAnnotations;

namespace NutriPulse.Contracts.Reminders;

public sealed class CreateReminderRequest : IValidatableObject
{
    [Required]
    [MinLength(1)]
    public string Title { get; init; } = string.Empty;

    public string Description { get; init; } = string.Empty;

    public bool IsEnabled { get; init; } = true;

    /// <summary>Time of day in 24-hour format (e.g. "14:30:00").</summary>
    [Required]
    public TimeOnly ScheduledTime { get; init; }

    /// <summary>
    /// Specific date for the reminder. Must be provided when <see cref="IsDaily"/> is false.
    /// </summary>
    public DateOnly? ScheduledDate { get; init; }

    /// <summary>When true the reminder repeats every day; <see cref="ScheduledDate"/> is ignored.</summary>
    public bool IsDaily { get; init; }

    public IEnumerable<ValidationResult> Validate(ValidationContext validationContext)
    {
        if (!IsDaily && ScheduledDate is null)
        {
            yield return new ValidationResult(
                "ScheduledDate is required for one-time reminders.",
                [nameof(ScheduledDate)]);
        }
    }
}
