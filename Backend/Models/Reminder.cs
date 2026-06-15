namespace NutriPulse.Models;

public sealed class Reminder
{
    public int Id { get; set; }
    public string UserId { get; set; } = string.Empty;
    public string Title { get; set; } = string.Empty;
    public string Description { get; set; } = string.Empty;
    public bool IsEnabled { get; set; }

    /// <summary>The time of day at which the reminder fires (24-hour clock).</summary>
    public TimeOnly ScheduledTime { get; set; }

    /// <summary>
    /// The specific date on which the reminder fires.
    /// Null when <see cref="IsDaily"/> is true.
    /// </summary>
    public DateOnly? ScheduledDate { get; set; }

    /// <summary>When true the reminder repeats every day at <see cref="ScheduledTime"/>.</summary>
    public bool IsDaily { get; set; }

    /// <summary>System-seeded reminder. Users may edit it but cannot delete it.</summary>
    public bool IsDefault { get; set; }

    public ApplicationUser User { get; set; } = null!;
}
