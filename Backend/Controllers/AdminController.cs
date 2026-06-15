using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using NutriPulse.Constants;
using NutriPulse.Contracts.Admin;
using NutriPulse.Data;
using NutriPulse.Enums;
using NutriPulse.Models;

namespace NutriPulse.Controllers;

/// <summary>
/// Admin-only endpoints for managing users and monitoring platform statistics.
/// Requires the <c>"Admin"</c> role — all other authenticated users receive <c>403 Forbidden</c>.
/// </summary>
/// <remarks>
/// <para>
/// <b>Access control:</b> the <c>[Authorize(Roles = AppRoles.Admin)]</c> attribute is applied
/// at the controller level. Any request from a non-admin JWT returns <c>403</c>; an absent
/// or invalid JWT returns <c>401</c>.
/// </para>
/// <para>
/// <b>Safety guards built into this controller:</b>
/// <list type="bullet">
///   <item>An admin cannot delete their own account (<c>400</c>).</item>
///   <item>The last remaining admin account cannot be deleted (<c>400</c>), preventing
///     a situation where no one can manage the platform.</item>
/// </list>
/// </para>
/// <para>
/// <b>Profile completeness flag:</b> the <c>profileComplete</c> field returned in the
/// user list is <c>true</c> only when all four health-profile fields are set:
/// <c>weightKg</c>, <c>heightCm</c>, <c>gender</c>, and <c>goal</c>. Incomplete profiles
/// will have <c>null</c> BMR and calorie targets in <c>GET /api/profile</c>.
/// </para>
/// </remarks>
[Authorize(Roles = AppRoles.Admin)]
[ApiController]
[Route("api/[controller]")]
public sealed class AdminController : NutriPulseController
{
    private readonly ApplicationDbContext _db;

    public AdminController(
        UserManager<ApplicationUser> userManager,
        ApplicationDbContext db)
        : base(userManager)
    {
        _db = db;
    }

    /// <summary>Get the total number of registered users on the platform.</summary>
    /// <remarks>
    /// Returns a simple count of all <c>ApplicationUser</c> records regardless of role,
    /// profile completeness, or active status.
    /// <para>
    /// <b>Response shape:</b> <c>{ count: int }</c>
    /// </para>
    /// </remarks>
    /// <response code="200">Returns the total registered user count.</response>
    /// <response code="401">Not authenticated.</response>
    /// <response code="403">Caller is not an admin.</response>
    [HttpGet("users/count")]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    public ActionResult<object> GetUserCount()
    {
        var count = _userManager.Users.Count();
        return Ok(new { count });
    }

    /// <summary>Get a paginated list of all registered users with their roles and profile info.</summary>
    /// <remarks>
    /// <para>
    /// Results are ordered alphabetically by username. Roles are fetched per-user via a
    /// separate Identity query (UserManager does not join roles in a single query).
    /// </para>
    /// <para>
    /// <b>Query parameters:</b>
    /// <list type="bullet">
    ///   <item><c>page</c> — 1-based page number (default 1).</item>
    ///   <item><c>pageSize</c> — users per page (default 20, clamped to 1–100).</item>
    ///   <item><c>search</c> — optional substring filter applied to both username and email
    ///     (case-insensitive).</item>
    /// </list>
    /// </para>
    /// <para>
    /// <b>Response shape:</b>
    /// <code>
    /// {
    ///   total, page, pageSize, totalPages,
    ///   users: [
    ///     {
    ///       id, userName, email,
    ///       roles: string[],     // e.g. ["User"] or ["Admin"]
    ///       age,
    ///       goal,                // "WeightLoss" | "Maintenance" | "WeightGain" | null
    ///       gender,              // "Male" | "Female" | null
    ///       weightKg,            // null until profile completed
    ///       heightCm,            // null until profile completed
    ///       profileComplete      // true when weightKg + heightCm + gender + goal are all set
    ///     }
    ///   ]
    /// }
    /// </code>
    /// </para>
    /// </remarks>
    /// <param name="page">1-based page number (default 1).</param>
    /// <param name="pageSize">Number of users per page (default 20, max 100).</param>
    /// <param name="search">Optional substring matched against username or email.</param>
    /// <response code="200">Returns users array plus pagination metadata.</response>
    /// <response code="401">Not authenticated.</response>
    /// <response code="403">Caller is not an admin.</response>
    [HttpGet("users")]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<object>> GetUsers(
        [FromQuery] int page = 1,
        [FromQuery] int pageSize = 20,
        [FromQuery] string? search = null)
    {
        pageSize = Math.Clamp(pageSize, 1, 100);

        var query = _userManager.Users.AsQueryable();

        if (!string.IsNullOrWhiteSpace(search))
        {
            var term = search.Trim().ToLower();
            query = query.Where(u =>
                (u.UserName != null && u.UserName.ToLower().Contains(term)) ||
                (u.Email    != null && u.Email.ToLower().Contains(term)));
        }

        var total = query.Count();
        var users = query
            .OrderBy(u => u.UserName)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToList();

        // Fetch roles for each user (UserManager doesn't join roles in a single query)
        var userDtos = new List<object>();
        foreach (var u in users)
        {
            var roles = await _userManager.GetRolesAsync(u);
            userDtos.Add(new
            {
                id            = u.Id,
                userName      = u.UserName,
                email         = u.Email,
                roles,
                age           = u.Age,
                goal          = u.Goal?.ToString(),
                gender        = u.Gender?.ToString(),
                weightKg      = u.WeightKg,
                heightCm      = u.HeightCm,
                profileComplete = u.WeightKg.HasValue && u.HeightCm.HasValue && u.Gender.HasValue && u.Goal.HasValue,
            });
        }

        return Ok(new
        {
            total,
            page,
            pageSize,
            totalPages = (int)Math.Ceiling(total / (double)pageSize),
            users = userDtos,
        });
    }

    /// <summary>Delete a user account by ID.</summary>
    /// <remarks>
    /// <para>
    /// <b>Safety guards (both return <c>400</c>):</b>
    /// <list type="bullet">
    ///   <item>An admin cannot delete their own account — use account-deletion flows
    ///     outside the admin panel for self-service.</item>
    ///   <item>The last remaining admin account cannot be deleted — at least one admin
    ///     must always exist to manage the platform.</item>
    /// </list>
    /// </para>
    /// <para>
    /// Deleting a user removes the Identity record and cascades to all associated data
    /// (daily logs, meals, reminders) depending on the database cascade configuration.
    /// </para>
    /// </remarks>
    /// <param name="id">The Identity user ID (string GUID).</param>
    /// <response code="204">User deleted successfully.</response>
    /// <response code="400">Cannot delete your own account or the last admin.</response>
    /// <response code="401">Not authenticated.</response>
    /// <response code="403">Caller is not an admin.</response>
    /// <response code="404">No user with the given ID exists.</response>
    [HttpDelete("users/{id}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult> DeleteUser(string id)
    {
        // Prevent self-deletion
        if (id == GetUserId())
            return BadRequest(new { message = "You cannot delete your own account." });

        var target = await _userManager.FindByIdAsync(id);
        if (target is null)
            return NotFound(new { message = "User not found." });

        // Prevent deleting the very last admin
        var targetRoles = await _userManager.GetRolesAsync(target);
        if (targetRoles.Contains(AppRoles.Admin))
        {
            var adminCount = (await _userManager.GetUsersInRoleAsync(AppRoles.Admin)).Count;
            if (adminCount <= 1)
                return BadRequest(new { message = "Cannot delete the last admin account." });
        }

        var result = await _userManager.DeleteAsync(target);
        if (!result.Succeeded)
            return BadRequest(new { errors = result.Errors.Select(e => e.Description) });

        return NoContent();
    }

    /// <summary>Update a user's profile and account information.</summary>
    /// <remarks>
    /// <para>
    /// Allows an admin to edit any user's username, email, age, gender, goal,
    /// weight, and height. This is a full replace — all supplied fields overwrite
    /// the existing values.
    /// </para>
    /// <para>
    /// <c>gender</c> and <c>goal</c> are sent as strings and parsed to the corresponding
    /// enum values (<c>"Male"/"Female"</c> and <c>"WeightLoss"/"Maintenance"/"WeightGain"</c>).
    /// An unrecognised string sets the field to <c>null</c>.
    /// </para>
    /// </remarks>
    /// <param name="id">The Identity user ID.</param>
    /// <param name="request">Updated user data.</param>
    /// <response code="204">User updated successfully.</response>
    /// <response code="400">Validation error or username / email conflict.</response>
    /// <response code="401">Not authenticated.</response>
    /// <response code="403">Caller is not an admin.</response>
    /// <response code="404">No user with the given ID exists.</response>
    [HttpPut("users/{id}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult> UpdateUser(string id, [FromBody] AdminUpdateUserRequest request)
    {
        var user = await _userManager.FindByIdAsync(id);
        if (user is null)
            return NotFound(new { message = "User not found." });

        user.UserName = request.UserName;
        user.Email    = request.Email;
        user.Age      = request.Age;
        user.Gender   = request.Gender is not null && Enum.TryParse<Gender>(request.Gender, out var g) ? g : null;
        user.Goal     = request.Goal is not null && Enum.TryParse<Goal>(request.Goal, out var gl) ? gl : null;
        user.WeightKg = request.WeightKg;
        user.HeightCm = request.HeightCm;

        var result = await _userManager.UpdateAsync(user);
        if (!result.Succeeded)
            return BadRequest(new { errors = result.Errors.Select(e => e.Description).ToList() });

        return NoContent();
    }

    /// <summary>Get the distribution of users by their selected fitness goal.</summary>
    /// <remarks>
    /// <para>
    /// Only counts users who have a <c>Goal</c> set (i.e. completed their health profile).
    /// Users with an incomplete profile are excluded from the counts.
    /// </para>
    /// <para>
    /// All three goal types are always present in the response, even if their count is zero,
    /// so the client can render a consistent chart without null-checking.
    /// </para>
    /// <para>
    /// <b>Response shape:</b>
    /// <code>
    /// [
    ///   { goal: "WeightLoss",  count: int },
    ///   { goal: "Maintenance", count: int },
    ///   { goal: "WeightGain",  count: int }
    /// ]
    /// </code>
    /// </para>
    /// </remarks>
    /// <response code="200">Returns counts for each goal type.</response>
    /// <response code="401">Not authenticated.</response>
    /// <response code="403">Caller is not an admin.</response>
    [HttpGet("stats/goal-distribution")]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    public ActionResult<object> GetGoalDistribution()
    {
        var distribution = _userManager.Users
            .Where(u => u.Goal != null)
            .GroupBy(u => u.Goal)
            .Select(g => new
            {
                goal = g.Key.ToString(),
                count = g.Count()
            })
            .ToList();

        // Ensure all three goal types are always present in the response
        var allGoals = new[] { Goal.WeightLoss, Goal.Maintenance, Goal.WeightGain };
        var result = allGoals.Select(g => new
        {
            goal = g.ToString(),
            count = distribution.FirstOrDefault(d => d.goal == g.ToString())?.count ?? 0
        });

        return Ok(result);
    }

    /// <summary>Get the distribution of users by gender.</summary>
    /// <remarks>
    /// <para>
    /// Only counts users who have a <c>Gender</c> set (i.e. completed their health profile).
    /// Users with an incomplete profile are excluded from the counts.
    /// </para>
    /// <para>
    /// Both gender entries are always present in the response, even if their count is zero,
    /// so the client can render a consistent chart without null-checking.
    /// </para>
    /// <para>
    /// <b>Response shape:</b>
    /// <code>
    /// [
    ///   { gender: "Male",   count: int },
    ///   { gender: "Female", count: int }
    /// ]
    /// </code>
    /// </para>
    /// </remarks>
    /// <response code="200">Returns counts for Male and Female.</response>
    /// <response code="401">Not authenticated.</response>
    /// <response code="403">Caller is not an admin.</response>
    [HttpGet("stats/gender-distribution")]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    public ActionResult<object> GetGenderDistribution()
    {
        var distribution = _userManager.Users
            .Where(u => u.Gender != null)
            .GroupBy(u => u.Gender)
            .Select(g => new
            {
                gender = g.Key.ToString(),
                count = g.Count()
            })
            .ToList();

        var allGenders = new[] { Gender.Male, Gender.Female };
        var result = allGenders.Select(g => new
        {
            gender = g.ToString(),
            count = distribution.FirstOrDefault(d => d.gender == g.ToString())?.count ?? 0
        });

        return Ok(result);
    }
}
