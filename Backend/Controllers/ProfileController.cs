using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using NutriPulse.Common;
using NutriPulse.Models;
using NutriPulse.Contracts.Profile;
using NutriPulse.Services;

namespace NutriPulse.Controllers;

/// <summary>
/// Manages the current user's health profile and provides BMR / calorie-goal calculations.
/// All endpoints require a valid JWT (<c>Authorization: Bearer {token}</c>).
/// </summary>
/// <remarks>
/// <b>BMR formula — Mifflin-St Jeor equation:</b>
/// <code>
/// base  = (10 × weightKg) + (6.25 × heightCm) − (5 × age)
/// male  = base + 5
/// female = base − 161
/// </code>
/// Returns <c>null</c> when <c>Gender</c>, <c>WeightKg</c>, or <c>HeightCm</c> have not been saved yet.
/// Call <c>PUT /api/profile</c> to complete the profile before relying on BMR-derived values.
///
/// <b>Calorie goal adjustments (applied to BMR):</b>
/// <list type="bullet">
///   <item><b>WeightLoss</b>  — BMR − 500 kcal/day (gradual deficit)</item>
///   <item><b>Maintenance</b> — BMR (no adjustment)</item>
///   <item><b>WeightGain</b>  — BMR + 300 kcal/day (lean bulk surplus)</item>
/// </list>
/// </remarks>
[Authorize]
[ApiController]
[Route("api/[controller]")]
public sealed class ProfileController(
    UserManager<ApplicationUser> userManager,
    IDietaryPlanService dietaryPlanService)
    : NutriPulseController(userManager)
{

    /// <summary>Retrieve the current user's health profile.</summary>
    /// <remarks>
    /// <para>
    /// Returns stored health metrics together with the server-calculated BMR and
    /// suggested daily calorie target based on the user's chosen goal.
    /// </para>
    /// <para>
    /// <b>Response shape:</b>
    /// <code>
    /// {
    ///   userName, email, age,
    ///   gender?,          // null until profile is completed
    ///   weightKg?,        // null until profile is completed
    ///   heightCm?,        // null until profile is completed
    ///   goal?,            // WeightLoss | Maintenance | WeightGain
    ///   bmr?,             // null when gender/weight/height are missing
    ///   suggestedCalories?,  // null when bmr or goal are missing
    ///   calorieGoalNote?     // human-readable explanation of the goal adjustment
    /// }
    /// </code>
    /// </para>
    /// </remarks>
    /// <response code="200">Returns the health profile and calculated BMR / calorie goal.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    [HttpGet]
    [ProducesResponseType(typeof(ProfileResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<ProfileResponse>> GetProfile()
    {
        var user = await GetCurrentUserAsync();
        if (user is null) return Unauthorized();

        return Ok(BuildProfileResponse(user));
    }

    /// <summary>Save or update the current user's health profile.</summary>
    /// <remarks>
    /// <para>
    /// Persists gender, age, weight, height, and the calorie goal. After saving,
    /// the response includes the freshly recalculated BMR and the adjusted daily calorie target.
    /// </para>
    /// <para>
    /// <b>Calorie goal adjustments (applied on top of BMR):</b>
    /// <list type="bullet">
    ///   <item><b>WeightLoss</b>  — BMR − 500 kcal (supports ~0.5 kg/week loss)</item>
    ///   <item><b>Maintenance</b> — BMR (maintain current weight)</item>
    ///   <item><b>WeightGain</b>  — BMR + 300 kcal (supports lean mass gain)</item>
    /// </list>
    /// </para>
    /// <para>
    /// The response shape is identical to <c>GET /api/profile</c>. After a successful
    /// update, <c>bmr</c> and <c>suggestedCalories</c> will always be non-null because
    /// all required fields are present.
    /// </para>
    /// </remarks>
    /// <param name="request">Gender, age, weight (kg), height (cm), and calorie goal.</param>
    /// <response code="200">Profile saved. Returns the updated profile with BMR and calorie goal.</response>
    /// <response code="400">One or more field values failed validation.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    [HttpPut]
    [ProducesResponseType(typeof(ProfileResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<ProfileResponse>> UpdateProfile(UpdateProfileRequest request)
    {
        var user = await GetCurrentUserAsync();
        if (user is null) return Unauthorized();

        user.Gender = request.Gender;
        user.Age = request.Age;
        user.WeightKg = request.WeightKg;
        user.HeightCm = request.HeightCm;
        user.Goal = request.Goal;

        var result = await _userManager.UpdateAsync(user);
        if (!result.Succeeded)
        {
            return BadRequest(new { Errors = result.Errors.Select(e => e.Description) });
        }

        var bmr = NutritionCalculator.CalculateBmr(user);
        var (suggestedCalories, _) = NutritionCalculator.GetCalorieGoal(bmr, user.Goal);
        await dietaryPlanService.AssignPlanAsync(user, suggestedCalories);

        return Ok(BuildProfileResponse(user));
    }

    private static ProfileResponse BuildProfileResponse(ApplicationUser user)
    {
        var bmr = NutritionCalculator.CalculateBmr(user);
        var (suggestedCalories, note) = NutritionCalculator.GetCalorieGoal(bmr, user.Goal);

        return new ProfileResponse
        {
            UserName = user.UserName ?? string.Empty,
            Email = user.Email ?? string.Empty,
            Age = user.Age,
            Gender = user.Gender,
            WeightKg = user.WeightKg,
            HeightCm = user.HeightCm,
            Goal = user.Goal,
            Bmr = bmr,
            SuggestedCalories = suggestedCalories,
            CalorieGoalNote = note
        };
    }
}
