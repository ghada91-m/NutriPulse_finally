using NutriPulse.Models;

namespace NutriPulse.Repositories;

public interface IChatRepository
{
    Task<IReadOnlyList<ChatMessage>> GetConversationAsync(string userId);
    Task<ChatMessage> AddMessageAsync(string userId, bool senderIsAdmin, string content);
    Task<Dictionary<string, ChatMessage>> GetLastMessagesAsync(IEnumerable<string> userIds);
}
