namespace NutriPulse.Contracts.Reminders;

public sealed class ReminderResponse
{
    public int Id { get; init; }
    public string Title { get; init; } = string.Empty;
    public string Description { get; init; } = string.Empty;
    public bool IsEnabled { get; init; }
    public TimeOnly ScheduledTime { get; init; }
    public DateOnly? ScheduledDate { get; init; }
    public bool IsDaily { get; init; }
    public bool IsDefault { get; init; }
}
