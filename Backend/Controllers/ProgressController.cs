using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using NutriPulse.Common;
using NutriPulse.Contracts.Progress;
using NutriPulse.Data;
using NutriPulse.Enums;
using NutriPulse.Models;

namespace NutriPulse.Controllers;

/// <summary>
/// Provides long-term health analytics, trend data, and personalised recommendations
/// for the Progress page dashboard.
/// All endpoints require a valid JWT (<c>Authorization: Bearer {token}</c>).
/// </summary>
/// <remarks>
/// <para>
/// All analytics are computed on demand from the authenticated user's <c>DailyLog</c>
/// records and health profile stored in the database. No separate progress-tracking
/// table is required.
/// </para>
/// <para>
/// <b>Fixed reference values used throughout this controller:</b>
/// <list type="bullet">
///   <item>Daily water goal: <b>8 cups</b> (≈ 2 litres — standard daily recommendation)</item>
///   <item>Daily step goal: <b>10,000 steps</b></item>
///   <item>Optimal sleep: <b>8 hours</b> (healthy range 7–9 h)</item>
///   <item>Healthy BMI range: <b>18.5 – 24.9</b></item>
/// </list>
/// </para>
/// <para>
/// <b>The <c>days</c> parameter</b> on most endpoints (default 7, clamped to 1–90) controls
/// how far back the query looks. Only <c>DailyLog</c> rows that physically exist in the
/// database are included — days the user never opened the app are excluded from averages
/// (they are not counted as zeros). This avoids penalising users for days without activity,
/// while still giving an accurate picture of behaviour on days they did engage.
/// </para>
/// </remarks>
[Authorize]
[ApiController]
[Route("api/[controller]")]
public sealed class ProgressController(
    ApplicationDbContext db,
    UserManager<ApplicationUser> userManager)
    : NutriPulseController(userManager)
{
    private const int DailyWaterGoalCups = 8;
    private const int DailyStepGoal = 10_000;

    // ──────────────────────────────────────────────────────────────────────────
    //  1.  Health Score
    // ──────────────────────────────────────────────────────────────────────────

    /// <summary>Get the user's overall health score (0–100) with a per-component breakdown.</summary>
    /// <remarks>
    /// <para>
    /// The score is split equally across five components, each contributing up to 20 points:
    /// <list type="bullet">
    ///   <item><b>BMI</b> — 20 pts when BMI is 18.5–24.9; graded down for deviation.</item>
    ///   <item><b>Calorie goal</b> — ratio of avg calories consumed to suggested daily target
    ///     (last 7 days); 0 when profile is incomplete.</item>
    ///   <item><b>Hydration</b> — ratio of avg daily cups to goal of 8 (last 7 days).</item>
    ///   <item><b>Activity</b> — ratio of avg daily steps to goal of 10,000 (last 7 days).</item>
    ///   <item><b>Sleep</b> — proximity to 8 hours; 0 when no sleep data has been logged.</item>
    /// </list>
    /// </para>
    /// <para>
    /// <b>Status labels:</b> 80–100 → <c>"Excellent"</c>, 60–79 → <c>"Good"</c>,
    /// &lt;60 → <c>"Needs Improvement"</c>.
    /// </para>
    /// <para>
    /// <b>Response shape:</b>
    /// <code>
    /// {
    ///   score: int,           // 0–100 (sum of the five component scores)
    ///   status: string,       // "Excellent" | "Good" | "Needs Improvement"
    ///   bmiScore: int,        // 0–20
    ///   calorieScore: int,    // 0–20
    ///   hydrationScore: int,  // 0–20
    ///   activityScore: int,   // 0–20
    ///   sleepScore: int       // 0–20
    /// }
    /// </code>
    /// </para>
    /// </remarks>
    /// <response code="200">Returns the overall health score and component breakdown.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    [HttpGet("summary")]
    [ProducesResponseType(typeof(HealthScoreResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<HealthScoreResponse>> GetHealthScore()
    {
        var user = await GetCurrentUserAsync();
        if (user is null) return Unauthorized();

        var logs = await GetLogsWithMeals(GetUserId(), 7);
        var bmr = NutritionCalculator.CalculateBmr(user);
        var (targetCalories, _) = NutritionCalculator.GetCalorieGoal(bmr, user.Goal);

        var bmi = CalculateBmi(user);
        var bmiScore = ScoreBmi(bmi);
        var calorieScore = ScoreCalories(logs, targetCalories);
        var hydrationScore = ScoreHydration(logs);
        var activityScore = ScoreActivity(logs);
        var sleepScore = ScoreSleep(logs);

        var total = bmiScore + calorieScore + hydrationScore + activityScore + sleepScore;
        var status = total >= 80 ? "Excellent" : total >= 60 ? "Good" : "Needs Improvement";

        return Ok(new HealthScoreResponse
        {
            Score = total,
            Status = status,
            BmiScore = bmiScore,
            CalorieScore = calorieScore,
            HydrationScore = hydrationScore,
            ActivityScore = activityScore,
            SleepScore = sleepScore,
        });
    }

    // ──────────────────────────────────────────────────────────────────────────
    //  2.  Health Status (BMI)
    // ──────────────────────────────────────────────────────────────────────────

    /// <summary>Get the user's current BMI value and WHO health classification.</summary>
    /// <remarks>
    /// <para>
    /// BMI is computed as <c>weightKg / (heightCm / 100)²</c>. Both <c>bmi</c> and
    /// <c>classification</c> are <c>null</c> when the profile is incomplete
    /// (either <c>weightKg</c> or <c>heightCm</c> is missing).
    /// </para>
    /// <para>
    /// <b>WHO classification thresholds:</b>
    /// <list type="bullet">
    ///   <item>BMI &lt; 18.5 → <c>"Underweight"</c></item>
    ///   <item>18.5 – 24.9  → <c>"Healthy"</c></item>
    ///   <item>25.0 – 29.9  → <c>"Overweight"</c></item>
    ///   <item>≥ 30.0       → <c>"Obese"</c></item>
    /// </list>
    /// </para>
    /// <para>
    /// <b>Response shape:</b>
    /// <code>
    /// {
    ///   bmi: decimal | null,            // rounded to 1 decimal place
    ///   classification: string | null,  // "Underweight" | "Healthy" | "Overweight" | "Obese"
    ///   healthyBmiMin: 18.5,
    ///   healthyBmiMax: 24.9
    /// }
    /// </code>
    /// </para>
    /// </remarks>
    /// <response code="200">Returns the BMI value, classification, and healthy range reference.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    [HttpGet("health-status")]
    [ProducesResponseType(typeof(HealthStatusResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<HealthStatusResponse>> GetHealthStatus()
    {
        var user = await GetCurrentUserAsync();
        if (user is null) return Unauthorized();

        var bmi = CalculateBmi(user);

        return Ok(new HealthStatusResponse
        {
            Bmi = bmi.HasValue ? Math.Round(bmi.Value, 1) : null,
            Classification = bmi is null ? null : ClassifyBmi(bmi.Value),
            HealthyBmiMin = 18.5m,
            HealthyBmiMax = 24.9m,
        });
    }

    // ──────────────────────────────────────────────────────────────────────────
    //  3.  Goal Progress
    // ──────────────────────────────────────────────────────────────────────────

    /// <summary>Get the user's progress toward their fitness goal based on current weight.</summary>
    /// <remarks>
    /// <para>
    /// Because NutriPulse does not store a user-defined target weight, the target is derived
    /// from the user's height and a healthy BMI reference point:
    /// <list type="bullet">
    ///   <item><b>WeightLoss / Maintenance</b> — target BMI 22.5 (midpoint of healthy range):
    ///     <c>targetWeightKg = 22.5 × (heightCm / 100)²</c></item>
    ///   <item><b>WeightGain</b> — target BMI 18.5 (lower bound of healthy range):
    ///     <c>targetWeightKg = 18.5 × (heightCm / 100)²</c></item>
    /// </list>
    /// </para>
    /// <para>
    /// <b>Completion percentage</b> measures proximity to the derived target weight. A deviation
    /// of ≥ 30% of the target weight maps to 0% completion; being at or past the target = 100%.
    /// Maintenance goal always returns 100%.
    /// </para>
    /// <para>
    /// <b>Response shape:</b>
    /// <code>
    /// {
    ///   goal: "WeightLoss" | "Maintenance" | "WeightGain" | null,
    ///   currentWeightKg: decimal | null,
    ///   targetWeightKg: decimal | null,   // derived; not a user-entered value
    ///   remainingKg: decimal | null,      // positive = need to lose, negative = need to gain
    ///   completionPercent: int            // 0–100
    /// }
    /// </code>
    /// </para>
    /// </remarks>
    /// <response code="200">Returns goal progress details including current and target weight.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    [HttpGet("goal-progress")]
    [ProducesResponseType(typeof(GoalProgressResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<GoalProgressResponse>> GetGoalProgress()
    {
        var user = await GetCurrentUserAsync();
        if (user is null) return Unauthorized();

        decimal? targetWeight = null;
        decimal? remainingKg = null;
        int completionPercent = 0;

        if (user.HeightCm.HasValue)
        {
            var hm = user.HeightCm.Value / 100m;
            var targetBmi = user.Goal == Goal.WeightGain ? 18.5m : 22.5m;
            targetWeight = Math.Round(targetBmi * hm * hm, 1);
        }

        if (user.WeightKg.HasValue && targetWeight.HasValue)
        {
            remainingKg = Math.Round(user.WeightKg.Value - targetWeight.Value, 1);

            if (user.Goal == Goal.Maintenance)
            {
                completionPercent = 100;
            }
            else
            {
                var distanceKg = Math.Abs(remainingKg.Value);
                var maxDistance = targetWeight.Value * 0.3m; // 30% deviation = 0% completion
                var rawPercent = maxDistance > 0
                    ? (1m - distanceKg / maxDistance) * 100m
                    : 100m;
                completionPercent = (int)Math.Clamp(Math.Round(rawPercent), 0m, 100m);
            }
        }

        return Ok(new GoalProgressResponse
        {
            Goal = user.Goal?.ToString(),
            CurrentWeightKg = user.WeightKg,
            TargetWeightKg = targetWeight,
            RemainingKg = remainingKg,
            CompletionPercent = completionPercent,
        });
    }

    // ──────────────────────────────────────────────────────────────────────────
    //  4.  Weight Trend
    // ──────────────────────────────────────────────────────────────────────────

    /// <summary>Get weight trend data for the requested period.</summary>
    /// <remarks>
    /// <para>
    /// NutriPulse currently stores only the user's most recently recorded weight — there is
    /// no weight history table. This endpoint returns that single data point so the client can
    /// display a starting reference on the chart. Historical entries will appear automatically
    /// once weight-history tracking is added to the platform.
    /// </para>
    /// <para>
    /// <b>Query parameter:</b> <c>period</c> — <c>"weekly"</c>, <c>"monthly"</c>, or
    /// <c>"yearly"</c> (default <c>"weekly"</c>). The period value is echoed back in the
    /// response and can be used by the client to label the chart axis.
    /// </para>
    /// <para>
    /// <b>Response shape:</b>
    /// <code>
    /// {
    ///   period: string,
    ///   dataPoints: [ { date: "yyyy-MM-dd", weightKg: decimal } ],
    ///   note: string   // explains the single-point limitation
    /// }
    /// </code>
    /// </para>
    /// </remarks>
    /// <param name="period">Chart time range — <c>weekly</c>, <c>monthly</c>, or <c>yearly</c>.</param>
    /// <response code="200">Returns available weight data points and a note on data availability.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    [HttpGet("weight-trend")]
    [ProducesResponseType(typeof(WeightTrendResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<WeightTrendResponse>> GetWeightTrend(
        [FromQuery] string period = "weekly")
    {
        var user = await GetCurrentUserAsync();
        if (user is null) return Unauthorized();

        var dataPoints = new List<WeightDataPoint>();
        if (user.WeightKg.HasValue)
        {
            dataPoints.Add(new WeightDataPoint
            {
                Date = DateOnly.FromDateTime(DateTime.UtcNow),
                WeightKg = user.WeightKg.Value,
            });
        }

        return Ok(new WeightTrendResponse
        {
            Period = period,
            DataPoints = dataPoints,
            Note = "Weight history is not yet stored. Only the current recorded weight is shown. " +
                   "Historical entries will appear once weight-history tracking is enabled.",
        });
    }

    // ──────────────────────────────────────────────────────────────────────────
    //  5.  Nutrition Progress
    // ──────────────────────────────────────────────────────────────────────────

    /// <summary>Get average daily nutrition metrics over the last N days.</summary>
    /// <remarks>
    /// <para>
    /// Averages are computed over the <c>DailyLog</c> rows that exist in the database for
    /// the requested period. Days where the user never opened the app (no log row) are
    /// excluded from the denominator to avoid artificially lowering averages.
    /// </para>
    /// <para>
    /// <b>Calorie formula per day:</b>
    /// <code>
    /// for each meal ingredient: proteinG = proteinPer100g × quantityGrams / 100
    ///                           carbsG   = carbsPer100g   × quantityGrams / 100
    /// daily totals: totalProteinG = sum, totalCarbsG = sum
    /// dailyCalories = (totalProteinG + totalCarbsG) × 4  (kcal)
    /// </code>
    /// Fat intake is not available because the ingredient catalogue does not store fat per 100 g.
    /// </para>
    /// <para>
    /// <b>Response shape:</b>
    /// <code>
    /// {
    ///   days: int,
    ///   targetCalories: decimal,          // 0 when profile is incomplete
    ///   avgDailyCalories: decimal,
    ///   calorieAchievementPercent: int,   // capped at 100
    ///   avgProteinG: decimal,
    ///   avgCarbsG: decimal
    /// }
    /// </code>
    /// </para>
    /// </remarks>
    /// <param name="days">Number of past days to analyse (default 7, min 1, max 90).</param>
    /// <response code="200">Returns average daily nutrition for the period.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    [HttpGet("nutrition")]
    [ProducesResponseType(typeof(NutritionProgressResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<NutritionProgressResponse>> GetNutritionProgress(
        [FromQuery] int days = 7)
    {
        days = Math.Clamp(days, 1, 90);

        var user = await GetCurrentUserAsync();
        if (user is null) return Unauthorized();

        var logs = await GetLogsWithMeals(GetUserId(), days);
        var bmr = NutritionCalculator.CalculateBmr(user);
        var (targetCalories, _) = NutritionCalculator.GetCalorieGoal(bmr, user.Goal);

        var statsPerDay = logs.Select(ComputeDailyNutrition).ToList();
        var avgCalories = statsPerDay.Count > 0 ? statsPerDay.Average(s => s.Calories) : 0m;
        var avgProtein = statsPerDay.Count > 0 ? statsPerDay.Average(s => s.ProteinG) : 0m;
        var avgCarbs = statsPerDay.Count > 0 ? statsPerDay.Average(s => s.CarbsG) : 0m;

        var target = targetCalories ?? 0m;
        var achievementPct = target > 0
            ? (int)Math.Clamp(Math.Round(avgCalories / target * 100m), 0m, 100m)
            : 0;

        return Ok(new NutritionProgressResponse
        {
            Days = days,
            TargetCalories = Math.Round(target, 0),
            AvgDailyCalories = Math.Round(avgCalories, 0),
            CalorieAchievementPercent = achievementPct,
            AvgProteinG = Math.Round(avgProtein, 1),
            AvgCarbsG = Math.Round(avgCarbs, 1),
        });
    }

    // ──────────────────────────────────────────────────────────────────────────
    //  6.  Hydration Progress
    // ──────────────────────────────────────────────────────────────────────────

    /// <summary>Get average daily hydration metrics over the last N days.</summary>
    /// <remarks>
    /// <para>
    /// The daily water goal is fixed at <b>8 cups</b> (≈ 2 litres), the standard daily
    /// recommendation. A day counts as "goal met" when <c>waterCups ≥ 8</c>.
    /// </para>
    /// <para>
    /// <b>Response shape:</b>
    /// <code>
    /// {
    ///   days: int,
    ///   dailyGoalCups: 8,
    ///   avgDailyCups: decimal,
    ///   goalAchievementPercent: int,  // (avg / 8) × 100, capped at 100
    ///   daysGoalMet: int              // out of the logged days in the period
    /// }
    /// </code>
    /// </para>
    /// </remarks>
    /// <param name="days">Number of past days to analyse (default 7, min 1, max 90).</param>
    /// <response code="200">Returns average hydration for the period.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    [HttpGet("hydration")]
    [ProducesResponseType(typeof(HydrationProgressResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<HydrationProgressResponse>> GetHydrationProgress(
        [FromQuery] int days = 7)
    {
        days = Math.Clamp(days, 1, 90);
        var logs = await GetLogsWithMeals(GetUserId(), days);

        var avgCups = logs.Count > 0 ? (decimal)logs.Average(l => l.WaterCups) : 0m;
        var daysGoalMet = logs.Count(l => l.WaterCups >= DailyWaterGoalCups);
        var achievementPct = (int)Math.Clamp(
            Math.Round(avgCups / DailyWaterGoalCups * 100m), 0m, 100m);

        return Ok(new HydrationProgressResponse
        {
            Days = days,
            DailyGoalCups = DailyWaterGoalCups,
            AvgDailyCups = Math.Round(avgCups, 1),
            GoalAchievementPercent = achievementPct,
            DaysGoalMet = daysGoalMet,
        });
    }

    // ──────────────────────────────────────────────────────────────────────────
    //  7.  Activity Progress
    // ──────────────────────────────────────────────────────────────────────────

    /// <summary>Get average daily step count and activity metrics over the last N days.</summary>
    /// <remarks>
    /// <para>
    /// The daily step goal is fixed at <b>10,000 steps</b>. A day counts as "goal met"
    /// when <c>steps ≥ 10,000</c>.
    /// </para>
    /// <para>
    /// <b>Response shape:</b>
    /// <code>
    /// {
    ///   days: int,
    ///   dailyGoalSteps: 10000,
    ///   avgDailySteps: decimal,
    ///   totalSteps: int,              // sum over the queried period
    ///   goalAchievementPercent: int,  // (avg / 10 000) × 100, capped at 100
    ///   daysGoalMet: int
    /// }
    /// </code>
    /// </para>
    /// </remarks>
    /// <param name="days">Number of past days to analyse (default 7, min 1, max 90).</param>
    /// <response code="200">Returns activity metrics for the period.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    [HttpGet("activity")]
    [ProducesResponseType(typeof(ActivityProgressResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<ActivityProgressResponse>> GetActivityProgress(
        [FromQuery] int days = 7)
    {
        days = Math.Clamp(days, 1, 90);
        var logs = await GetLogsWithMeals(GetUserId(), days);

        var avgSteps = logs.Count > 0 ? (decimal)logs.Average(l => l.Steps) : 0m;
        var totalSteps = logs.Sum(l => l.Steps);
        var daysGoalMet = logs.Count(l => l.Steps >= DailyStepGoal);
        var achievementPct = (int)Math.Clamp(
            Math.Round(avgSteps / DailyStepGoal * 100m), 0m, 100m);

        return Ok(new ActivityProgressResponse
        {
            Days = days,
            DailyGoalSteps = DailyStepGoal,
            AvgDailySteps = Math.Round(avgSteps, 0),
            TotalSteps = totalSteps,
            GoalAchievementPercent = achievementPct,
            DaysGoalMet = daysGoalMet,
        });
    }

    // ──────────────────────────────────────────────────────────────────────────
    //  8.  Sleep Analytics
    // ──────────────────────────────────────────────────────────────────────────

    /// <summary>Get sleep analytics and a per-day trend over the last N days.</summary>
    /// <remarks>
    /// <para>
    /// The optimal sleep target is <b>8 hours</b> (healthy range 7–9 h). The quality score
    /// (0–100) is based on proximity to the optimum:
    /// <list type="bullet">
    ///   <item>7–9 h         → 100 pts</item>
    ///   <item>6–7 h or 9–10 h → 70 pts</item>
    ///   <item>5–6 h or 10–11 h → 40 pts</item>
    ///   <item>&lt;5 h or &gt;11 h → 15 pts</item>
    ///   <item>0 h (not logged)  → 0 pts</item>
    /// </list>
    /// </para>
    /// <para>
    /// <b>Quality labels:</b> 80–100 → <c>"Excellent"</c>, 60–79 → <c>"Good"</c>,
    /// 40–59 → <c>"Fair"</c>, &lt;40 → <c>"Poor"</c>.
    /// </para>
    /// <para>
    /// <b>Response shape:</b>
    /// <code>
    /// {
    ///   days: int,
    ///   avgSleepHours: decimal,
    ///   qualityScore: int,       // 0–100
    ///   qualityLabel: string,    // "Excellent" | "Good" | "Fair" | "Poor"
    ///   trend: [
    ///     { date: "yyyy-MM-dd", hours: decimal }
    ///   ]
    /// }
    /// </code>
    /// </para>
    /// </remarks>
    /// <param name="days">Number of past days to analyse (default 7, min 1, max 90).</param>
    /// <response code="200">Returns sleep averages and a per-day trend array.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    [HttpGet("sleep")]
    [ProducesResponseType(typeof(SleepProgressResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<SleepProgressResponse>> GetSleepProgress(
        [FromQuery] int days = 7)
    {
        days = Math.Clamp(days, 1, 90);
        var logs = await GetLogsWithMeals(GetUserId(), days);

        var avgSleep = logs.Count > 0 ? logs.Average(l => l.SleepHours) : 0m;
        var qualityScore = SleepQualityScore(avgSleep);
        var qualityLabel = qualityScore >= 80 ? "Excellent"
                         : qualityScore >= 60 ? "Good"
                         : qualityScore >= 40 ? "Fair"
                         : "Poor";

        var trend = logs
            .OrderBy(l => l.Date)
            .Select(l => new SleepDataPoint { Date = l.Date, Hours = l.SleepHours })
            .ToList();

        return Ok(new SleepProgressResponse
        {
            Days = days,
            AvgSleepHours = Math.Round(avgSleep, 1),
            QualityScore = qualityScore,
            QualityLabel = qualityLabel,
            Trend = trend,
        });
    }

    // ──────────────────────────────────────────────────────────────────────────
    //  9.  Weekly Summary
    // ──────────────────────────────────────────────────────────────────────────

    /// <summary>Get an overall performance summary for the last 7 days.</summary>
    /// <remarks>
    /// <para>
    /// Provides a quick-view card with key health metrics for the most recent week,
    /// suitable for a summary widget on the Progress page.
    /// </para>
    /// <para>
    /// <b>Meal logging streak</b> counts consecutive days, working backwards from today,
    /// where the user logged at least one meal.
    /// </para>
    /// <para>
    /// <b>Weekly score</b> (0–100) is the average of four achievement percentages:
    /// calorie goal achievement, hydration achievement, activity achievement, and
    /// sleep quality score.
    /// </para>
    /// <para>
    /// <b>Response shape:</b>
    /// <code>
    /// {
    ///   mealLoggingStreak: int,    // consecutive days ending today with ≥ 1 meal
    ///   hydrationGoalDays: int,    // days where waterCups ≥ 8
    ///   avgDailyCalories: decimal,
    ///   avgDailySteps: decimal,
    ///   avgSleepHours: decimal,
    ///   weeklyScore: int           // 0–100 composite
    /// }
    /// </code>
    /// </para>
    /// </remarks>
    /// <response code="200">Returns the 7-day performance summary.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    [HttpGet("weekly-summary")]
    [ProducesResponseType(typeof(WeeklySummaryResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<WeeklySummaryResponse>> GetWeeklySummary()
    {
        var user = await GetCurrentUserAsync();
        if (user is null) return Unauthorized();

        var logs = await GetLogsWithMeals(GetUserId(), 7);
        var bmr = NutritionCalculator.CalculateBmr(user);
        var (targetCalories, _) = NutritionCalculator.GetCalorieGoal(bmr, user.Goal);

        var statsPerDay = logs.Select(ComputeDailyNutrition).ToList();
        var avgCalories = statsPerDay.Count > 0 ? statsPerDay.Average(s => s.Calories) : 0m;
        var avgSteps = logs.Count > 0 ? (decimal)logs.Average(l => l.Steps) : 0m;
        var avgSleep = logs.Count > 0 ? logs.Average(l => l.SleepHours) : 0m;
        var hydrationGoalDays = logs.Count(l => l.WaterCups >= DailyWaterGoalCups);

        // Meal logging streak — consecutive days ending today with at least one meal
        var streak = 0;
        var expected = DateOnly.FromDateTime(DateTime.UtcNow);
        foreach (var log in logs.OrderByDescending(l => l.Date))
        {
            if (log.Date == expected && log.Meals.Count > 0)
            {
                streak++;
                expected = expected.AddDays(-1);
            }
            else break;
        }

        // Weekly score — average of the four achievement ratios (each 0–100)
        var avgCups = logs.Count > 0 ? (decimal)logs.Average(l => l.WaterCups) : 0m;
        var calorieAch = targetCalories is > 0
            ? (double)Math.Clamp(avgCalories / targetCalories.Value, 0m, 1m) * 100
            : 0.0;
        var hydrationAch = (double)Math.Clamp(avgCups / DailyWaterGoalCups, 0m, 1m) * 100;
        var activityAch = (double)Math.Clamp(avgSteps / DailyStepGoal, 0m, 1m) * 100;
        var sleepAch = (double)SleepQualityScore(avgSleep);
        var weeklyScore = (int)Math.Clamp(
            Math.Round((calorieAch + hydrationAch + activityAch + sleepAch) / 4), 0, 100);

        return Ok(new WeeklySummaryResponse
        {
            MealLoggingStreak = streak,
            HydrationGoalDays = hydrationGoalDays,
            AvgDailyCalories = Math.Round(avgCalories, 0),
            AvgDailySteps = Math.Round(avgSteps, 0),
            AvgSleepHours = Math.Round(avgSleep, 1),
            WeeklyScore = weeklyScore,
        });
    }

    // ──────────────────────────────────────────────────────────────────────────
    //  10. AI Health Coach
    // ──────────────────────────────────────────────────────────────────────────

    /// <summary>Get personalised health recommendations based on recent activity and profile.</summary>
    /// <remarks>
    /// <para>
    /// Generates up to 6 contextual recommendations by comparing the last 7 days of logs
    /// against the user's profile and goals. Rules are evaluated in priority order so the
    /// most impactful issues appear first.
    /// </para>
    /// <para>
    /// <b>Rule evaluation order:</b>
    /// <list type="number">
    ///   <item>Hydration — avg cups &lt; 6</item>
    ///   <item>Sleep too short — avg &lt; 7 h</item>
    ///   <item>Sleep too long — avg &gt; 9 h</item>
    ///   <item>Low activity — avg steps &lt; 5,000</item>
    ///   <item>Calorie under-eating — &lt; 80% of target</item>
    ///   <item>Calorie over-eating — &gt; 120% of target</item>
    ///   <item>BMI-specific advice (obese / overweight / underweight)</item>
    ///   <item>Low protein — avg &lt; 50 g on days with meals</item>
    ///   <item>Meal logging consistency — fewer than 4 logged days</item>
    ///   <item>Goal-specific motivational tip</item>
    /// </list>
    /// </para>
    /// <para>
    /// <b>Response shape:</b>
    /// <code>
    /// { recommendations: string[] }   // up to 6 entries
    /// </code>
    /// </para>
    /// </remarks>
    /// <response code="200">Returns up to 6 personalised health recommendations.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    [HttpGet("ai-coach")]
    [ProducesResponseType(typeof(AiCoachResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<AiCoachResponse>> GetAiCoach()
    {
        var user = await GetCurrentUserAsync();
        if (user is null) return Unauthorized();

        var logs = await GetLogsWithMeals(GetUserId(), 7);
        var bmr = NutritionCalculator.CalculateBmr(user);
        var (targetCalories, _) = NutritionCalculator.GetCalorieGoal(bmr, user.Goal);
        var bmi = CalculateBmi(user);

        var statsPerDay = logs.Select(ComputeDailyNutrition).ToList();
        var avgCalories = statsPerDay.Count > 0 ? statsPerDay.Average(s => s.Calories) : 0m;
        var avgProtein = statsPerDay.Count > 0 ? statsPerDay.Average(s => s.ProteinG) : 0m;
        var avgCups = logs.Count > 0 ? (decimal)logs.Average(l => l.WaterCups) : 0m;
        var avgSleep = logs.Count > 0 ? logs.Average(l => l.SleepHours) : 0m;
        var avgSteps = logs.Count > 0 ? (decimal)logs.Average(l => l.Steps) : 0m;
        var daysWithMeals = logs.Count(l => l.Meals.Count > 0);

        var tips = new List<string>();

        if (avgCups < 6m)
            tips.Add("Increase your daily water intake to at least 8 cups — staying hydrated supports metabolism, energy, and appetite control.");

        if (avgSleep > 0m && avgSleep < 7m)
            tips.Add("Aim for 7–9 hours of sleep per night. Consistent rest supports hormonal balance, appetite regulation, and recovery.");

        if (avgSleep > 9m)
            tips.Add("You are averaging more than 9 hours of sleep. Oversleeping can indicate low activity levels or fatigue — try adding a short morning walk.");

        if (avgSteps < 5_000m)
            tips.Add("Try to reach 10,000 steps daily. Even a 20-minute walk adds significantly — consider taking stairs and short walking breaks.");

        if (targetCalories is > 0)
        {
            var ratio = avgCalories / targetCalories.Value;
            if (ratio < 0.8m)
                tips.Add("You are consuming significantly fewer calories than your target. Log all meals to ensure accurate tracking and avoid nutrient deficiencies.");
            else if (ratio > 1.2m)
                tips.Add("Your average calorie intake exceeds your goal by 20% or more. Review portion sizes and logged meals to stay on track.");
        }

        if (bmi.HasValue)
        {
            if (bmi.Value >= 30m)
                tips.Add("Your BMI suggests obesity. A moderate calorie deficit combined with daily movement can make a meaningful difference — consult a healthcare provider for a personalised plan.");
            else if (bmi.Value is >= 25m and < 30m)
                tips.Add("Your BMI is in the overweight range. Focus on portion control and increasing daily movement to gradually reach a healthier weight.");
            else if (bmi.Value < 18.5m)
                tips.Add("Your BMI indicates you are underweight. Increasing calorie and protein intake with regular strength training can support healthy weight gain.");
        }

        if (daysWithMeals > 0 && avgProtein < 50m)
            tips.Add("Your average protein intake appears low on logged days. Add lean sources such as chicken, fish, eggs, or legumes to each meal.");

        if (daysWithMeals < 4)
            tips.Add("You logged meals on fewer than 4 of the last 7 days. Consistent logging gives you the most accurate nutrition insights and helps you stay on track.");

        switch (user.Goal)
        {
            case Goal.WeightLoss:
                tips.Add("For sustainable weight loss, pair your calorie deficit with at least 30 minutes of moderate-intensity exercise on most days.");
                break;
            case Goal.WeightGain:
                tips.Add("To support healthy weight gain, prioritise protein-rich meals and a calorie surplus — especially after strength training sessions.");
                break;
            case Goal.Maintenance:
                tips.Add("Great work maintaining your weight! Consistent meal logging and regular activity are the keys to sustaining your current balance.");
                break;
        }

        return Ok(new AiCoachResponse { Recommendations = tips.Take(6).ToList() });
    }

    // ──────────────────────────────────────────────────────────────────────────
    //  Private helpers
    // ──────────────────────────────────────────────────────────────────────────

    private async Task<List<DailyLog>> GetLogsWithMeals(string userId, int days)
    {
        var from = DateOnly.FromDateTime(DateTime.UtcNow.AddDays(-(days - 1)));
        var to = DateOnly.FromDateTime(DateTime.UtcNow);

        return await db.DailyLogs
            .Include(l => l.Meals)
                .ThenInclude(m => m.MealIngredients)
                    .ThenInclude(mi => mi.Ingredient)
            .Where(l => l.UserId == userId && l.Date >= from && l.Date <= to)
            .ToListAsync();
    }

    private static decimal? CalculateBmi(ApplicationUser user)
    {
        if (!user.WeightKg.HasValue || !user.HeightCm.HasValue) return null;
        var hm = user.HeightCm.Value / 100m;
        return user.WeightKg.Value / (hm * hm);
    }

    private static string ClassifyBmi(decimal bmi) =>
        bmi < 18.5m ? "Underweight"
        : bmi < 25m ? "Healthy"
        : bmi < 30m ? "Overweight"
        : "Obese";

    private static (decimal Calories, decimal ProteinG, decimal CarbsG) ComputeDailyNutrition(DailyLog log)
    {
        decimal protein = 0m, carbs = 0m;
        foreach (var meal in log.Meals)
            foreach (var mi in meal.MealIngredients)
            {
                protein += mi.Ingredient.ProteinPer100g * mi.QuantityGrams / 100m;
                carbs += mi.Ingredient.CarbsPer100g * mi.QuantityGrams / 100m;
            }
        return ((protein + carbs) * 4m, protein, carbs);
    }

    private static int ScoreBmi(decimal? bmi) => bmi switch
    {
        null                   => 0,
        >= 18.5m and < 25m     => 20,
        >= 17m and < 18.5m     => 15,
        >= 25m and < 27.5m     => 15,
        >= 16m and < 17m       => 10,
        >= 27.5m and < 30m     => 10,
        _                      => 5,
    };

    private static int ScoreCalories(List<DailyLog> logs, decimal? targetCalories)
    {
        if (logs.Count == 0 || targetCalories is null or <= 0) return 0;
        var avg = logs.Select(ComputeDailyNutrition).Average(s => s.Calories);
        return (int)Math.Round(Math.Clamp((double)(avg / targetCalories.Value), 0.0, 1.0) * 20);
    }

    private static int ScoreHydration(List<DailyLog> logs)
    {
        if (logs.Count == 0) return 0;
        return (int)Math.Round(
            Math.Clamp(logs.Average(l => l.WaterCups) / DailyWaterGoalCups, 0.0, 1.0) * 20);
    }

    private static int ScoreActivity(List<DailyLog> logs)
    {
        if (logs.Count == 0) return 0;
        return (int)Math.Round(
            Math.Clamp(logs.Average(l => l.Steps) / DailyStepGoal, 0.0, 1.0) * 20);
    }

    private static int ScoreSleep(List<DailyLog> logs)
    {
        if (logs.Count == 0) return 0;
        var avg = logs.Average(l => l.SleepHours);
        // Returns 0–20 (health score component = quality score / 5)
        return SleepQualityScore(avg) / 5;
    }

    // Returns 0–100 quality score based on proximity to 8 hours.
    private static int SleepQualityScore(decimal hours) => hours switch
    {
        0m                    => 0,
        >= 7m and <= 9m       => 100,
        >= 6m and <= 10m      => 70,
        >= 5m and <= 11m      => 40,
        _                     => 15,
    };
}
