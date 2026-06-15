using Mapster;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.SignalR;
using NutriPulse.Constants;
using NutriPulse.Contracts.Chat;
using NutriPulse.Hubs;
using NutriPulse.Models;
using NutriPulse.Repositories;

namespace NutriPulse.Controllers;

/// <summary>
/// Admin-side support chat management.
/// All endpoints require a valid JWT with the <c>Admin</c> role.
/// </summary>
[Authorize(Roles = AppRoles.Admin)]
[ApiController]
[Route("api/admin/chat")]
public sealed class AdminChatController(
    IChatRepository chatRepository,
    IHubContext<ChatHub> hubContext,
    UserManager<ApplicationUser> userManager) : NutriPulseController(userManager)
{
    /// <summary>List all users eligible for a support conversation.</summary>
    /// <remarks>
    /// Returns every user in the <c>User</c> role together with a snapshot of their latest
    /// message (if any). Users who have never sent a message are included with
    /// <c>lastMessage</c> and <c>lastMessageAt</c> set to <c>null</c>.
    /// Results are ordered by most-recent-message-first, then alphabetically by email.
    /// </remarks>
    /// <response code="200">Returns the list of users with optional last-message preview.</response>
    /// <response code="401">Missing or invalid JWT token.</response>
    /// <response code="403">Caller is not in the Admin role.</response>
    [HttpGet("conversations")]
    [ProducesResponseType(typeof(IReadOnlyList<ConversationSummaryResponse>), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    public async Task<ActionResult<IReadOnlyList<ConversationSummaryResponse>>> GetConversations()
    {
        var users = await _userManager.GetUsersInRoleAsync(AppRoles.User);
        var userIds = users.Select(u => u.Id);
        var lastMessages = await chatRepository.GetLastMessagesAsync(userIds);

        var result = users
            .Select(u =>
            {
                lastMessages.TryGetValue(u.Id, out var last);
                return new ConversationSummaryResponse
                {
                    UserId = u.Id,
                    UserName = u.UserName ?? string.Empty,
                    Email = u.Email ?? string.Empty,
                    LastMessage = last?.Content,
                    LastMessageAt = last?.SentAt,
                };
            })
            .OrderByDescending(c => c.LastMessageAt)
            .ThenBy(c => c.Email)
            .ToList();

        return Ok(result);
    }

    /// <summary>Get the full message history of a specific user's support conversation.</summary>
    /// <remarks>
    /// Messages are ordered chronologically (oldest first).
    /// Use <c>senderIsAdmin</c> to distinguish who wrote each message:
    /// <c>false</c> = the user, <c>true</c> = the admin.
    /// </remarks>
    /// <param name="userId">The ID of the user whose conversation to retrieve.</param>
    /// <response code="200">Returns the ordered list of messages (may be empty).</response>
    /// <response code="401">Missing or invalid JWT token.</response>
    /// <response code="403">Caller is not in the Admin role.</response>
    /// <response code="404">No user with the given ID exists in the User role.</response>
    [HttpGet("conversations/{userId}")]
    [ProducesResponseType(typeof(IReadOnlyList<ChatMessageResponse>), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<IReadOnlyList<ChatMessageResponse>>> GetConversation(string userId)
    {
        var user = await _userManager.FindByIdAsync(userId);
        if (user is null || !await _userManager.IsInRoleAsync(user, AppRoles.User))
            return NotFound();

        var messages = await chatRepository.GetConversationAsync(userId);
        return Ok(messages.Adapt<IReadOnlyList<ChatMessageResponse>>());
    }

    /// <summary>Send a text message to a specific user on behalf of the admin.</summary>
    /// <remarks>
    /// After the message is persisted the server pushes it in real time to the target
    /// user via SignalR (<c>ReceiveMessage</c> event on the <c>/hubs/chat</c> hub).
    /// </remarks>
    /// <param name="userId">The ID of the user to send the message to.</param>
    /// <param name="request">The message content (max 2 000 characters).</param>
    /// <response code="201">Message sent. Returns the saved message.</response>
    /// <response code="400">Validation failed (e.g. empty or too-long content).</response>
    /// <response code="401">Missing or invalid JWT token.</response>
    /// <response code="403">Caller is not in the Admin role.</response>
    /// <response code="404">No user with the given ID exists in the User role.</response>
    [HttpPost("conversations/{userId}")]
    [ProducesResponseType(typeof(ChatMessageResponse), StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status403Forbidden)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<ActionResult<ChatMessageResponse>> SendMessage(string userId, SendMessageRequest request)
    {
        var user = await _userManager.FindByIdAsync(userId);
        if (user is null || !await _userManager.IsInRoleAsync(user, AppRoles.User))
            return NotFound();

        var message = await chatRepository.AddMessageAsync(userId, senderIsAdmin: true, request.Content);
        var response = message.Adapt<ChatMessageResponse>();

        await hubContext.Clients
            .Group(ChatHub.UserGroup(userId))
            .SendAsync("ReceiveMessage", response);

        return CreatedAtAction(nameof(GetConversation), new { userId }, response);
    }
}
