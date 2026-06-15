using System.ComponentModel.DataAnnotations;

namespace NutriPulse.Contracts.Chat;

public sealed class SendMessageRequest
{
    [Required]
    [MaxLength(2000)]
    public string Content { get; init; } = string.Empty;
}
