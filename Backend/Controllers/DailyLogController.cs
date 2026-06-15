using Mapster;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using NutriPulse.Contracts.DailyLog;
using NutriPulse.Models;
using NutriPulse.Repositories;

namespace NutriPulse.Controllers;

/// <summary>
/// Manages the daily activity log (water intake, steps, sleep) for the home dashboard.
/// All endpoints require a valid JWT (<c>Authorization: Bearer {token}</c>).
/// </summary>
/// <remarks>
/// One <c>DailyLog</c> record exists per user per calendar day.
/// If no record exists for the requested date it is created automatically with all counters
/// set to zero — the client never needs to create a log explicitly.
///
/// <b>Calorie formula used for meal totals:</b>
/// <code>
/// nutrientPer100g × quantityGrams / 100  →  per-ingredient protein/carbs
/// (totalProteinG + totalCarbsG) × 4      →  totalCaloriesFromMeals (kcal)
/// </code>
/// Note: <c>MealSummary</c> objects inside the response carry per-meal <c>proteinG</c> and
/// <c>carbsG</c> but no per-meal calorie field. Compute on the client:
/// <c>(proteinG + carbsG) × 4</c>.
/// </remarks>
[Authorize]
[ApiController]
[Route("api/[controller]")]
public sealed class DailyLogController(IDailyLogRepository dailyLogRepository, UserManager<ApplicationUser> userManager)
    : NutriPulseController(userManager)
{
    /// <summary>Retrieve the daily activity log for today or a specific date.</summary>
    /// <remarks>
    /// <para>
    /// Returns water intake, steps, sleep hours, and a nutrition summary for all meals
    /// logged on the requested day.
    /// </para>
    /// <para>
    /// If no log exists for the requested date one is created automatically with all
    /// counters set to zero. Omit the <c>date</c> parameter to get today's log (UTC).
    /// </para>
    /// <para>
    /// <b>Response shape:</b>
    /// <code>
    /// {
    ///   date,                    // "yyyy-MM-dd"
    ///   waterCups,               // 0–100
    ///   steps,                   // 0–100 000
    ///   sleepHours,              // 0–24
    ///   totalProteinG,           // sum across all meals
    ///   totalCarbsG,             // sum across all meals
    ///   totalCaloriesFromMeals,  // (totalProteinG + totalCarbsG) × 4
    ///   meals: [
    ///     { id, name, proteinG, carbsG }  // per-meal summary only — no per-meal calories
    ///   ]
    /// }
    /// </code>
    /// </para>
    /// </remarks>
    /// <param name="date">
    /// Optional date in <c>yyyy-MM-dd</c> format. Defaults to the current UTC date.
    /// </param>
    /// <response code="200">Returns the daily log including meal nutrition totals.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    [HttpGet]
    [ProducesResponseType(typeof(DailyLogResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<DailyLogResponse>> GetDailyLog([FromQuery] DateOnly? date)
    {
        var targetDate = date ?? DateOnly.FromDateTime(DateTime.UtcNow);
        var log = await dailyLogRepository.GetOrCreateAsync(GetUserId(), targetDate);
        return Ok(log.Adapt<DailyLogResponse>());
    }

    /// <summary>Update water intake, step count, and sleep hours for today.</summary>
    /// <remarks>
    /// <para>
    /// Overwrites the activity counters for the current UTC date.
    /// A log record is created automatically if one does not yet exist for today.
    /// </para>
    /// <para>
    /// <b>Important:</b> this endpoint always targets <b>today</b> (UTC). Past dates are
    /// read-only — use <c>GET /api/dailylog?date=yyyy-MM-dd</c> to view historical data.
    /// Meal data on the log is not affected by this call; only the three activity counters
    /// (<c>waterCups</c>, <c>steps</c>, <c>sleepHours</c>) are overwritten.
    /// </para>
    /// <para>
    /// <b>Response shape:</b> same as <c>GET /api/dailylog</c> — the full updated log
    /// including the unchanged meal list and nutrition totals.
    /// </para>
    /// </remarks>
    /// <param name="request">Water cups (0–100), steps (0–100 000), and sleep hours (0–24).</param>
    /// <response code="200">Activity updated. Returns the full daily log for today.</response>
    /// <response code="400">One or more values are outside the allowed range.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    [HttpPut]
    [ProducesResponseType(typeof(DailyLogResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<DailyLogResponse>> UpdateDailyActivity(UpdateDailyActivityRequest request)
    {
        var log = await dailyLogRepository.UpdateActivityAsync(GetUserId(), request);
        return Ok(log.Adapt<DailyLogResponse>());
    }
}
