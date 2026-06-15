namespace NutriPulse.Contracts.Chat;

public sealed class ConversationSummaryResponse
{
    public string UserId { get; init; } = string.Empty;
    public string UserName { get; init; } = string.Empty;
    public string Email { get; init; } = string.Empty;
    public string? LastMessage { get; init; }
    public DateTime? LastMessageAt { get; init; }
}
