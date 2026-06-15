namespace NutriPulse.Contracts.Chat;

public sealed class ChatMessageResponse
{
    public int Id { get; init; }
    public string Content { get; init; } = string.Empty;
    public DateTime SentAt { get; init; }
    public bool SenderIsAdmin { get; init; }
}
