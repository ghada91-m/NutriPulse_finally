using NutriPulse.Common;
using NutriPulse.Contracts.Reminders;
using NutriPulse.Models;

namespace NutriPulse.Repositories;

public interface IReminderRepository
{
    Task<IReadOnlyList<Reminder>> GetAllAsync(string userId);
    Task<Reminder?> GetByIdAsync(int id, string userId);
    Task<Reminder> CreateAsync(string userId, CreateReminderRequest request);
    Task<ServiceResult<Reminder>> UpdateAsync(int id, string userId, UpdateReminderRequest request);
    Task<bool> ToggleAsync(int id, string userId);
    Task<ServiceResult<bool>> DeleteAsync(int id, string userId);
    Task SeedDefaultRemindersAsync(string userId);
}
