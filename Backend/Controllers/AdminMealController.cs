using Mapster;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using NutriPulse.Constants;
using NutriPulse.Contracts.Meals;
using NutriPulse.Models;
using NutriPulse.Repositories;

namespace NutriPulse.Controllers;

/// <summary>
/// Admin-side meal management. Allows admins to view, edit and delete any user's meals.
/// All endpoints require a valid JWT with the <c>Admin</c> role.
/// </summary>
[Authorize(Roles = AppRoles.Admin)]
[ApiController]
[Route("api/admin/meals")]
public sealed class AdminMealController(
    IMealRepository mealRepository,
    UserManager<ApplicationUser> userManager) : NutriPulseController(userManager)
{
    /// <summary>Get all meals logged by a user on a specific date.</summary>
    /// <param name="userId">The ID of the user.</param>
    /// <param name="date">Date in <c>yyyy-MM-dd</c> format. Defaults to today (UTC).</param>
    /// <response code="200">Returns the list of meals with full ingredient details.</response>
    /// <response code="401">Missing or invalid JWT token.</response>
    /// <response code="403">Caller is not in the Admin role.</response>
    /// <response code="404">No user with the given ID exists in the User role.</response>
    [HttpGet("users/{userId}")]
    [ProducesResponseType(typeof(IReadOnlyList<MealDetailResponse>), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<IReadOnlyList<MealDetailResponse>>> GetUserMeals(
        string userId, [FromQuery] DateOnly? date)
    {
        var user = await _userManager.FindByIdAsync(userId);
        if (user is null || !await _userManager.IsInRoleAsync(user, AppRoles.User))
            return NotFound();

        var targetDate = date ?? DateOnly.FromDateTime(DateTime.UtcNow);
        var meals = await mealRepository.GetMealsByUserAndDateAsync(userId, targetDate);
        return Ok(meals.Adapt<IReadOnlyList<MealDetailResponse>>());
    }

    /// <summary>Get a single meal with its full ingredient breakdown.</summary>
    /// <param name="mealId">The ID of the meal to retrieve.</param>
    /// <response code="200">Returns the meal with all ingredients and nutrition values.</response>
    /// <response code="401">Missing or invalid JWT token.</response>
    /// <response code="403">Caller is not in the Admin role.</response>
    /// <response code="404">No meal with the given ID exists.</response>
    [HttpGet("{mealId:int}")]
    [ProducesResponseType(typeof(MealDetailResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<MealDetailResponse>> GetMeal(int mealId)
    {
        var meal = await mealRepository.AdminGetByIdAsync(mealId);
        if (meal is null) return NotFound();
        return Ok(meal.Adapt<MealDetailResponse>());
    }

    /// <summary>Update the name and ingredients of any user's meal.</summary>
    /// <param name="mealId">The ID of the meal to update.</param>
    /// <param name="request">New meal name and the complete replacement ingredient list.</param>
    /// <response code="200">Meal updated. Returns the updated meal with recalculated nutrition.</response>
    /// <response code="400">One or more ingredient IDs do not exist.</response>
    /// <response code="401">Missing or invalid JWT token.</response>
    /// <response code="403">Caller is not in the Admin role.</response>
    /// <response code="404">No meal with the given ID exists.</response>
    [HttpPut("{mealId:int}")]
    [ProducesResponseType(typeof(MealDetailResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<MealDetailResponse>> UpdateMeal(int mealId, UpdateMealRequest request)
    {
        var result = await mealRepository.AdminUpdateAsync(mealId, request);

        if (result.IsNotFound) return NotFound();
        if (!result.IsSuccess) return BadRequest(new { Message = result.Error });

        return Ok(result.Value!.Adapt<MealDetailResponse>());
    }

    /// <summary>Delete any user's meal.</summary>
    /// <param name="mealId">The ID of the meal to delete.</param>
    /// <response code="204">Meal deleted successfully.</response>
    /// <response code="401">Missing or invalid JWT token.</response>
    /// <response code="403">Caller is not in the Admin role.</response>
    /// <response code="404">No meal with the given ID exists.</response>
    [HttpDelete("{mealId:int}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult> DeleteMeal(int mealId)
    {
        var deleted = await mealRepository.AdminDeleteAsync(mealId);
        return deleted ? NoContent() : NotFound();
    }
}
