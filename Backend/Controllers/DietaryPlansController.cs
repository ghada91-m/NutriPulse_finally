using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using NutriPulse.Contracts.DietaryPlans;
using NutriPulse.Data;
using NutriPulse.Enums;
using NutriPulse.Models;
using NutriPulse.Services;

namespace NutriPulse.Controllers;

/// <summary>
/// Provides access to dietary plans — browsing all plans, retrieving the user's assigned plan,
/// and manually switching to another plan with the same goal.
/// </summary>
[Authorize]
[ApiController]
[Route("api/[controller]")]
public sealed class DietaryPlansController(
    UserManager<ApplicationUser> userManager,
    ApplicationDbContext db,
    IDietaryPlanService dietaryPlanService)
    : NutriPulseController(userManager)
{
    /// <summary>Get the current user's assigned dietary plan with full weekly schedule.</summary>
    /// <response code="200">Returns the assigned plan with meals grouped by day.</response>
    /// <response code="401">Missing or invalid JWT.</response>
    /// <response code="404">No plan assigned — profile is incomplete.</response>
    [HttpGet("my-plan")]
    [ProducesResponseType(typeof(MyPlanResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<MyPlanResponse>> GetMyPlan()
    {
        var userId = GetUserId();

        var assignment = await db.UserDietaryPlans
            .Include(udp => udp.DietaryPlan)
            .ThenInclude(dp => dp.Meals)
            .FirstOrDefaultAsync(udp => udp.UserId == userId);

        if (assignment is null)
        {
            return NotFound(new { Message = "No plan assigned. Please complete your profile first." });
        }

        var plan = assignment.DietaryPlan;

        var weekOrder = new[]
        {
            DayOfWeek.Monday, DayOfWeek.Tuesday, DayOfWeek.Wednesday,
            DayOfWeek.Thursday, DayOfWeek.Friday, DayOfWeek.Saturday, DayOfWeek.Sunday
        };

        var weeklySchedule = weekOrder
            .Select(day => new DayPlanDto
            {
                Day = day.ToString(),
                Meals = plan.Meals
                    .Where(m => m.DayOfWeek == day)
                    .OrderBy(m => m.MealType)
                    .Select(m => new PlanMealDto
                    {
                        MealType = m.MealType.ToString(),
                        Name = m.Name,
                        Description = m.Description,
                        EstimatedCalories = m.EstimatedCalories,
                        EstimatedProteinG = m.EstimatedProteinG,
                        EstimatedCarbsG = m.EstimatedCarbsG
                    })
                    .ToList()
            })
            .ToList();

        return Ok(new MyPlanResponse
        {
            PlanId = plan.Id,
            Name = plan.Name,
            Description = plan.Description,
            Goal = plan.Goal.ToString(),
            CaloriesMin = plan.CaloriesMin,
            CaloriesMax = plan.CaloriesMax,
            AssignedAt = assignment.AssignedAt,
            WeeklySchedule = weeklySchedule
        });
    }

    /// <summary>List all available dietary plans, optionally filtered by goal.</summary>
    /// <param name="goal">Optional goal filter: WeightLoss, Maintenance, or WeightGain.</param>
    /// <response code="200">Returns a list of plan summaries.</response>
    [HttpGet]
    [ProducesResponseType(typeof(List<DietaryPlanSummaryResponse>), StatusCodes.Status200OK)]
    public async Task<ActionResult<List<DietaryPlanSummaryResponse>>> GetAllPlans([FromQuery] string? goal)
    {
        var query = db.DietaryPlans.AsQueryable();

        if (!string.IsNullOrWhiteSpace(goal) && Enum.TryParse<Goal>(goal, ignoreCase: true, out var parsedGoal))
        {
            query = query.Where(p => p.Goal == parsedGoal);
        }

        var plans = await query
            .OrderBy(p => p.Goal)
            .ThenBy(p => p.CaloriesMin)
            .Select(p => new DietaryPlanSummaryResponse
            {
                Id = p.Id,
                Name = p.Name,
                Description = p.Description,
                Goal = p.Goal.ToString(),
                CaloriesMin = p.CaloriesMin,
                CaloriesMax = p.CaloriesMax
            })
            .ToListAsync();

        return Ok(plans);
    }

    /// <summary>Get full details of a specific plan including all meal entries.</summary>
    /// <param name="id">The plan ID.</param>
    /// <response code="200">Returns the plan with meals grouped by day.</response>
    /// <response code="404">Plan not found.</response>
    [HttpGet("{id:int}")]
    [ProducesResponseType(typeof(MyPlanResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<MyPlanResponse>> GetPlanById(int id)
    {
        var plan = await db.DietaryPlans
            .Include(dp => dp.Meals)
            .FirstOrDefaultAsync(dp => dp.Id == id);

        if (plan is null) return NotFound(new { Message = "Dietary plan not found." });

        var weekOrder = new[]
        {
            DayOfWeek.Monday, DayOfWeek.Tuesday, DayOfWeek.Wednesday,
            DayOfWeek.Thursday, DayOfWeek.Friday, DayOfWeek.Saturday, DayOfWeek.Sunday
        };

        var weeklySchedule = weekOrder
            .Select(day => new DayPlanDto
            {
                Day = day.ToString(),
                Meals = plan.Meals
                    .Where(m => m.DayOfWeek == day)
                    .OrderBy(m => m.MealType)
                    .Select(m => new PlanMealDto
                    {
                        MealType = m.MealType.ToString(),
                        Name = m.Name,
                        Description = m.Description,
                        EstimatedCalories = m.EstimatedCalories,
                        EstimatedProteinG = m.EstimatedProteinG,
                        EstimatedCarbsG = m.EstimatedCarbsG
                    })
                    .ToList()
            })
            .ToList();

        return Ok(new MyPlanResponse
        {
            PlanId = plan.Id,
            Name = plan.Name,
            Description = plan.Description,
            Goal = plan.Goal.ToString(),
            CaloriesMin = plan.CaloriesMin,
            CaloriesMax = plan.CaloriesMax,
            AssignedAt = DateTime.MinValue,
            WeeklySchedule = weeklySchedule
        });
    }

    /// <summary>Manually select a dietary plan whose goal matches your profile goal.</summary>
    /// <param name="id">The plan ID to switch to.</param>
    /// <response code="200">Plan assigned successfully.</response>
    /// <response code="400">The plan's goal does not match your profile goal.</response>
    /// <response code="404">Plan not found.</response>
    [HttpPost("{id:int}/select")]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult> SelectPlan(int id)
    {
        var plan = await db.DietaryPlans.FindAsync(id);
        if (plan is null) return NotFound(new { Message = "Dietary plan not found." });

        var user = await GetCurrentUserAsync();
        if (user is null) return Unauthorized();

        if (user.Goal is null || plan.Goal != user.Goal)
        {
            return BadRequest(new
            {
                Message = $"This plan targets '{plan.Goal}' but your profile goal is '{user.Goal?.ToString() ?? "not set"}'. Update your profile goal first."
            });
        }

        await dietaryPlanService.AssignSpecificPlanAsync(user, id);

        return Ok(new { Message = $"Plan '{plan.Name}' has been assigned to your account." });
    }
}
