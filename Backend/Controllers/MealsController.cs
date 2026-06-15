using Mapster;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using NutriPulse.Contracts.DailyLog;
using NutriPulse.Contracts.Meals;
using NutriPulse.Models;
using NutriPulse.Repositories;

namespace NutriPulse.Controllers;

/// <summary>
/// Handles all meal operations: listing, logging, editing, and deleting meals.
/// All endpoints require a valid JWT (<c>Authorization: Bearer {token}</c>).
/// </summary>
/// <remarks>
/// <para>
/// Meals belong to a <c>DailyLog</c> record (one per user per day).
/// Each meal contains one or more ingredient–quantity pairs; the server computes all
/// nutrition values from the ingredient database — the client never sends calorie or
/// macro numbers directly.
/// </para>
/// <para>
/// <b>Server-side nutrition formula:</b>
/// <code>
/// per ingredient: proteinG = proteinPer100g × quantityGrams / 100
///                 carbsG   = carbsPer100g   × quantityGrams / 100
/// per meal:       totalProteinG = sum of ingredient proteinG values
///                 totalCarbsG   = sum of ingredient carbsG values
/// daily total:    totalCaloriesFromMeals = (totalProteinG + totalCarbsG) × 4  (kcal)
/// </code>
/// </para>
/// <para>
/// <b>Ownership rule:</b> every write operation (PUT, DELETE) checks that the meal
/// belongs to the authenticated user's daily log. A meal owned by another user returns
/// <c>404</c> (not <c>403</c>) to avoid leaking existence.
/// </para>
/// </remarks>
[Authorize]
[ApiController]
[Route("api/[controller]")]
public sealed class MealsController(
    IMealRepository mealRepository,
    IDailyLogRepository dailyLogRepository,
    UserManager<ApplicationUser> userManager)
    : NutriPulseController(userManager)
{
    /// <summary>Retrieve all meals logged for today or a specific date.</summary>
    /// <remarks>
    /// <para>
    /// Returns each meal with its per-meal protein and carbohydrate breakdown,
    /// plus cumulative daily totals across all meals.
    /// </para>
    /// <para>
    /// This endpoint returns the same <c>DailyLogResponse</c> shape as
    /// <c>GET /api/dailylog</c> — both are backed by the same repository call.
    /// Use whichever route is more convenient; the data is identical.
    /// </para>
    /// <para>
    /// <b>Note on per-meal calories:</b> <c>MealSummary</c> objects carry <c>proteinG</c>
    /// and <c>carbsG</c> but no calorie field. Compute on the client:
    /// <c>(proteinG + carbsG) × 4</c>.
    /// </para>
    /// </remarks>
    /// <param name="date">Optional date in <c>yyyy-MM-dd</c> format. Defaults to today (UTC).</param>
    /// <response code="200">Returns all meals for the day with full nutrition totals.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    [HttpGet]
    [ProducesResponseType(typeof(DailyLogResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<DailyLogResponse>> GetMeals([FromQuery] DateOnly? date)
    {
        var targetDate = date ?? DateOnly.FromDateTime(DateTime.UtcNow);
        var log = await dailyLogRepository.GetOrCreateAsync(GetUserId(), targetDate);
        return Ok(log.Adapt<DailyLogResponse>());
    }

    /// <summary>Log a new meal with its ingredients to today's daily log.</summary>
    /// <remarks>
    /// <para>
    /// Accepts a meal name and a list of ingredient–quantity pairs.
    /// </para>
    /// <para>
    /// <b>Business logic:</b>
    /// <list type="number">
    ///   <item>Validate that every <c>ingredientId</c> exists in the ingredient database
    ///     (<c>GET /api/ingredients</c>) — <c>400</c> if any ID is unknown.</item>
    ///   <item>For each ingredient, compute nutrition:
    ///     <c>nutrientPer100g × quantityGrams / 100</c>.</item>
    ///   <item>Sum protein and carbs across all ingredients to produce per-meal totals.</item>
    ///   <item>Attach the meal to today's <c>DailyLog</c> (auto-created if it doesn't exist).</item>
    ///   <item>Recalculate and return the full updated <c>DailyLogResponse</c>.</item>
    /// </list>
    /// </para>
    /// <para>
    /// <b>Request shape:</b>
    /// <code>
    /// {
    ///   name: string,
    ///   ingredients: [
    ///     { ingredientId: int, quantityGrams: decimal }  // quantityGrams range: 0.1–10 000
    ///   ]
    /// }
    /// </code>
    /// </para>
    /// </remarks>
    /// <param name="request">Meal name and a list of <c>{ ingredientId, quantityGrams }</c> pairs.</param>
    /// <response code="200">Meal logged. Returns the updated daily log with recalculated totals.</response>
    /// <response code="400">One or more ingredient IDs do not exist in the database.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    [HttpPost]
    [ProducesResponseType(typeof(DailyLogResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<DailyLogResponse>> AddMeal(AddMealRequest request)
    {
        var result = await dailyLogRepository.AddMealAsync(GetUserId(), request);

        if (!result.IsSuccess)
            return BadRequest(new { Message = result.Error });

        return Ok(result.Value!.Adapt<DailyLogResponse>());
    }

    /// <summary>Retrieve a single meal with its full ingredient breakdown.</summary>
    /// <remarks>
    /// <para>
    /// Returns the meal's name, per-meal nutrition totals, and each ingredient line
    /// with its individual contribution.
    /// </para>
    /// <para>
    /// <b>Response shape:</b>
    /// <code>
    /// {
    ///   id, name,
    ///   totalProteinG, totalCarbsG,
    ///   ingredients: [
    ///     {
    ///       ingredientId, ingredientName,
    ///       quantityGrams,
    ///       proteinG,   // proteinPer100g × quantityGrams / 100
    ///       carbsG      // carbsPer100g   × quantityGrams / 100
    ///     }
    ///   ]
    /// }
    /// </code>
    /// </para>
    /// </remarks>
    /// <param name="id">The ID of the meal to retrieve.</param>
    /// <response code="200">Returns the meal with all ingredients and nutrition values.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    /// <response code="404">No meal with the given ID exists, or it belongs to another user.</response>
    [HttpGet("{id:int}")]
    [ProducesResponseType(typeof(MealDetailResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<MealDetailResponse>> GetMeal(int id)
    {
        var meal = await mealRepository.GetByIdAsync(id, GetUserId());
        if (meal is null) return NotFound();
        return Ok(meal.Adapt<MealDetailResponse>());
    }

    /// <summary>Update the name and ingredients of an existing meal.</summary>
    /// <remarks>
    /// <para>
    /// <b>Full replacement:</b> the entire ingredient list is replaced — all previous
    /// ingredient rows are deleted and substituted with the ones supplied in the request.
    /// Send the complete desired ingredient list, not just the changed lines.
    /// </para>
    /// <para>
    /// <b>Business logic:</b>
    /// <list type="number">
    ///   <item>Verify the meal belongs to the authenticated user — <c>404</c> if not found or
    ///     owned by another user.</item>
    ///   <item>Validate that every <c>ingredientId</c> exists — <c>400</c> if any ID is unknown.</item>
    ///   <item>Delete all existing <c>MealIngredient</c> rows for this meal.</item>
    ///   <item>Insert the new ingredient rows and recompute nutrition totals.</item>
    ///   <item>Return the updated <c>MealDetailResponse</c>.</item>
    /// </list>
    /// </para>
    /// </remarks>
    /// <param name="id">The ID of the meal to update.</param>
    /// <param name="request">New meal name and the complete replacement ingredient list.</param>
    /// <response code="200">Meal updated. Returns the updated meal with recalculated nutrition values.</response>
    /// <response code="400">One or more ingredient IDs do not exist in the database.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    /// <response code="404">No meal with the given ID exists, or it belongs to another user.</response>
    [HttpPut("{id:int}")]
    [ProducesResponseType(typeof(MealDetailResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<MealDetailResponse>> UpdateMeal(int id, UpdateMealRequest request)
    {
        var result = await mealRepository.UpdateAsync(id, GetUserId(), request);

        if (result.IsNotFound) return NotFound();
        if (!result.IsSuccess) return BadRequest(new { Message = result.Error });

        return Ok(result.Value!.Adapt<MealDetailResponse>());
    }

    /// <summary>Delete a logged meal.</summary>
    /// <remarks>
    /// Permanently removes the meal and all of its <c>MealIngredient</c> rows from the
    /// daily log. The daily nutrition totals on the log are recalculated automatically.
    /// Only the owner of the meal can delete it — another user's meal ID returns <c>404</c>.
    /// </remarks>
    /// <param name="id">The ID of the meal to delete.</param>
    /// <response code="204">Meal deleted successfully. No content is returned.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    /// <response code="404">No meal with the given ID exists, or it belongs to another user.</response>
    [HttpDelete("{id:int}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult> DeleteMeal(int id)
    {
        var deleted = await mealRepository.DeleteAsync(id, GetUserId());
        return deleted ? NoContent() : NotFound();
    }
}
