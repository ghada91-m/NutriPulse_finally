using Microsoft.EntityFrameworkCore;
using NutriPulse.Data;
using NutriPulse.Models;

namespace NutriPulse.Repositories;

public sealed class ChatRepository(ApplicationDbContext db) : IChatRepository
{
    public async Task<IReadOnlyList<ChatMessage>> GetConversationAsync(string userId) =>
        await db.ChatMessages
            .Where(m => m.UserId == userId)
            .OrderBy(m => m.SentAt)
            .ToListAsync();

    public async Task<ChatMessage> AddMessageAsync(string userId, bool senderIsAdmin, string content)
    {
        var message = new ChatMessage
        {
            UserId = userId,
            SenderIsAdmin = senderIsAdmin,
            Content = content,
            SentAt = DateTime.UtcNow,
        };

        db.ChatMessages.Add(message);
        await db.SaveChangesAsync();
        return message;
    }

    public async Task<Dictionary<string, ChatMessage>> GetLastMessagesAsync(IEnumerable<string> userIds)
    {
        var ids = userIds.ToList();

        return await db.ChatMessages
            .Where(m => ids.Contains(m.UserId))
            .GroupBy(m => m.UserId)
            .Select(g => g.OrderByDescending(m => m.SentAt).First())
            .ToDictionaryAsync(m => m.UserId);
    }
}
