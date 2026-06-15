namespace NutriPulse.Models;

public sealed class ChatMessage
{
    public int Id { get; set; }

    /// <summary>The non-admin participant in this conversation.</summary>
    public string UserId { get; set; } = string.Empty;
    public ApplicationUser User { get; set; } = null!;

    /// <summary>True when the admin authored this message; false when the user did.</summary>
    public bool SenderIsAdmin { get; set; }

    public string Content { get; set; } = string.Empty;
    public DateTime SentAt { get; set; }
}
