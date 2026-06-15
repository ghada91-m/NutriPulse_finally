using NutriPulse.Common;
using NutriPulse.Contracts.Meals;
using NutriPulse.Models;

namespace NutriPulse.Repositories;

public interface IMealRepository
{
    Task<Meal?> GetByIdAsync(int id, string userId);
    Task<ServiceResult<Meal>> UpdateAsync(int id, string userId, UpdateMealRequest request);
    Task<bool> DeleteAsync(int id, string userId);

    Task<IReadOnlyList<Meal>> GetMealsByUserAndDateAsync(string userId, DateOnly date);
    Task<Meal?> AdminGetByIdAsync(int id);
    Task<ServiceResult<Meal>> AdminUpdateAsync(int id, UpdateMealRequest request);
    Task<bool> AdminDeleteAsync(int id);
}
