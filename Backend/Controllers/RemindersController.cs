using Mapster;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using NutriPulse.Contracts.Reminders;
using NutriPulse.Models;
using NutriPulse.Repositories;

namespace NutriPulse.Controllers;

/// <summary>
/// Manages per-user health reminders (medication, hydration, meals, workouts, etc.).
/// All endpoints require a valid JWT (<c>Authorization: Bearer {token}</c>).
/// </summary>
/// <remarks>
/// <para>
/// A reminder is either <b>daily</b> (fires every day at <c>scheduledTime</c>) or
/// <b>one-time</b> (fires once on <c>scheduledDate</c> at <c>scheduledTime</c>).
/// The <c>isDaily</c> flag controls which mode is active; when <c>isDaily = true</c>
/// the <c>scheduledDate</c> field is ignored and should be sent as <c>null</c>.
/// </para>
/// <para>
/// <b>Serialisation formats:</b>
/// <list type="bullet">
///   <item><c>scheduledTime</c> — <c>"HH:mm:ss"</c> (e.g. <c>"08:30:00"</c>)</item>
///   <item><c>scheduledDate</c> — <c>"yyyy-MM-dd"</c> (e.g. <c>"2025-12-31"</c>), or <c>null</c></item>
/// </list>
/// </para>
/// <para>
/// <b>Critical — description field:</b> <c>description</c> is a non-nullable <c>string</c>
/// on the backend. Always send <c>""</c> (empty string) when the user leaves it blank —
/// never send <c>null</c>, which causes a <c>400 Bad Request</c>.
/// </para>
/// <para>
/// <b>Ownership:</b> every operation is scoped to the authenticated user. Another
/// user's reminder ID returns <c>404</c> (not <c>403</c>) to avoid leaking existence.
/// </para>
/// </remarks>
[Authorize]
[ApiController]
[Route("api/[controller]")]
public sealed class RemindersController : NutriPulseController
{
    private readonly IReminderRepository _reminderRepository;

    public RemindersController(
        IReminderRepository reminderRepository,
        UserManager<ApplicationUser> userManager)
        : base(userManager)
    {
        _reminderRepository = reminderRepository;
    }

    /// <summary>List all reminders for the current user.</summary>
    /// <remarks>
    /// Returns every reminder owned by the authenticated user, regardless of whether
    /// it is enabled or disabled, daily or one-time.
    /// <para>
    /// <b>Response shape:</b>
    /// <code>
    /// [
    ///   {
    ///     id, title, description,
    ///     isEnabled,           // whether the reminder is active
    ///     scheduledTime,       // "HH:mm:ss"
    ///     scheduledDate,       // "yyyy-MM-dd" | null (null when isDaily = true)
    ///     isDaily              // true = repeat every day, false = one-time
    ///   }
    /// ]
    /// </code>
    /// </para>
    /// </remarks>
    /// <response code="200">Returns the list of reminders (may be empty).</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    [HttpGet]
    [ProducesResponseType(typeof(IReadOnlyList<ReminderResponse>), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<IReadOnlyList<ReminderResponse>>> GetReminders()
    {
        var reminders = await _reminderRepository.GetAllAsync(GetUserId());
        return Ok(reminders.Adapt<IReadOnlyList<ReminderResponse>>());
    }

    /// <summary>Retrieve a single reminder by ID.</summary>
    /// <remarks>
    /// Returns the full reminder record for the given ID, provided it belongs to the
    /// authenticated user. The response shape is identical to a single element from
    /// <c>GET /api/reminders</c>.
    /// </remarks>
    /// <param name="id">The reminder ID.</param>
    /// <response code="200">Returns the reminder.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    /// <response code="404">No reminder with the given ID exists, or it belongs to another user.</response>
    [HttpGet("{id:int}")]
    [ProducesResponseType(typeof(ReminderResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<ReminderResponse>> GetReminder(int id)
    {
        var reminder = await _reminderRepository.GetByIdAsync(id, GetUserId());
        if (reminder is null) return NotFound();
        return Ok(reminder.Adapt<ReminderResponse>());
    }

    /// <summary>Create a new reminder.</summary>
    /// <remarks>
    /// <para>
    /// <b>Request rules:</b>
    /// <list type="bullet">
    ///   <item>Always send <c>description</c> as a string — use <c>""</c> when empty, never <c>null</c>.</item>
    ///   <item>When <c>isDaily = true</c>, omit or send <c>scheduledDate: null</c>.</item>
    ///   <item>When <c>isDaily = false</c>, <c>scheduledDate</c> is required (<c>"yyyy-MM-dd"</c>).</item>
    ///   <item><c>scheduledTime</c> must be in <c>"HH:mm:ss"</c> format.</item>
    /// </list>
    /// </para>
    /// <para>
    /// On success returns <c>201 Created</c> with a <c>Location</c> header pointing to
    /// <c>GET /api/reminders/{id}</c> and the full <c>ReminderResponse</c> body.
    /// </para>
    /// </remarks>
    /// <param name="request">Reminder details: title, description, time, date, daily flag, and enabled state.</param>
    /// <response code="201">Reminder created. Returns the new reminder with its assigned ID.</response>
    /// <response code="400">One or more fields failed validation.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    [HttpPost]
    [ProducesResponseType(typeof(ReminderResponse), StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<ReminderResponse>> CreateReminder(CreateReminderRequest request)
    {
        var reminder = await _reminderRepository.CreateAsync(GetUserId(), request);
        return CreatedAtAction(nameof(GetReminder), new { id = reminder.Id }, reminder.Adapt<ReminderResponse>());
    }

    /// <summary>Fully update an existing reminder.</summary>
    /// <remarks>
    /// <para>
    /// Replaces all editable fields on the reminder: title, description, scheduled time,
    /// scheduled date, daily flag, and enabled state. Send the complete desired state —
    /// omitted fields are not preserved (this is a full replace, not a partial patch).
    /// </para>
    /// <para>
    /// Use this endpoint when the user changes the time or date of a reminder. After a
    /// successful update, reschedule the corresponding local notification on the mobile
    /// client using the new <c>scheduledTime</c> / <c>scheduledDate</c> values so the
    /// device notification stays in sync with the server record.
    /// </para>
    /// </remarks>
    /// <param name="id">The ID of the reminder to update.</param>
    /// <param name="request">The complete updated reminder data.</param>
    /// <response code="200">Reminder updated. Returns the updated reminder.</response>
    /// <response code="400">One or more fields failed validation.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    /// <response code="404">No reminder with the given ID exists, or it belongs to another user.</response>
    [HttpPut("{id:int}")]
    [ProducesResponseType(typeof(ReminderResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<ReminderResponse>> UpdateReminder(int id, UpdateReminderRequest request)
    {
        var result = await _reminderRepository.UpdateAsync(id, GetUserId(), request);
        if (result.IsNotFound) return NotFound();
        return Ok(result.Value!.Adapt<ReminderResponse>());
    }

    /// <summary>Toggle the enabled/disabled state of a reminder.</summary>
    /// <remarks>
    /// <para>
    /// Flips <c>isEnabled</c> without requiring the client to send the full reminder payload.
    /// If the reminder is currently enabled it becomes disabled, and vice versa.
    /// </para>
    /// <para>
    /// After a successful toggle the mobile client should cancel or reschedule the
    /// corresponding local notification to match the new <c>isEnabled</c> state:
    /// <list type="bullet">
    ///   <item>Toggled <b>off</b> → cancel the local notification.</item>
    ///   <item>Toggled <b>on</b>  → schedule the local notification.</item>
    /// </list>
    /// </para>
    /// </remarks>
    /// <param name="id">The ID of the reminder to toggle.</param>
    /// <response code="204">Toggle applied successfully. No content is returned.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    /// <response code="404">No reminder with the given ID exists, or it belongs to another user.</response>
    [HttpPatch("{id:int}/toggle")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult> ToggleReminder(int id)
    {
        var toggled = await _reminderRepository.ToggleAsync(id, GetUserId());
        return toggled ? NoContent() : NotFound();
    }

    /// <summary>Delete a reminder.</summary>
    /// <remarks>
    /// Permanently removes the reminder. After a successful delete the mobile client
    /// should also cancel the corresponding local notification via the notification
    /// service so no stale alert fires on the device.
    /// <para>
    /// Default (system-seeded) reminders cannot be deleted — they return <c>403 Forbidden</c>.
    /// The client should hide or disable the delete action when <c>isDefault = true</c>.
    /// </para>
    /// </remarks>
    /// <param name="id">The ID of the reminder to delete.</param>
    /// <response code="204">Reminder deleted successfully. No content is returned.</response>
    /// <response code="401">The request is missing or has an invalid JWT token.</response>
    /// <response code="403">The reminder is a default system reminder and cannot be deleted.</response>
    /// <response code="404">No reminder with the given ID exists, or it belongs to another user.</response>
    [HttpDelete("{id:int}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult> DeleteReminder(int id)
    {
        var result = await _reminderRepository.DeleteAsync(id, GetUserId());
        if (result.IsNotFound) return NotFound();
        if (!result.IsSuccess) return StatusCode(StatusCodes.Status403Forbidden, new { Message = result.Error });
        return NoContent();
    }
}
