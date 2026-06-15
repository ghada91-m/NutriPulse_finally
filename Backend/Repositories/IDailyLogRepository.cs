using NutriPulse.Common;
using NutriPulse.Contracts.DailyLog;
using NutriPulse.Models;

namespace NutriPulse.Repositories;

public interface IDailyLogRepository
{
    Task<DailyLog> GetOrCreateAsync(string userId, DateOnly date);
    Task<DailyLog> UpdateActivityAsync(string userId, UpdateDailyActivityRequest request);
    Task<ServiceResult<DailyLog>> AddMealAsync(string userId, AddMealRequest request);
}
