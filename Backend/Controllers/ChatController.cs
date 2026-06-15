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
/// Support chat for the authenticated user.
/// Each user has a single conversation thread with the admin.
/// All endpoints require a valid JWT (<c>Authorization: Bearer {token}</c>).
/// </summary>
[Authorize(Roles = AppRoles.User)]
[ApiController]
[Route("api/chat")]
public sealed class ChatController(
    IChatRepository chatRepository,
    IHubContext<ChatHub> hubContext,
    UserManager<ApplicationUser> userManager) : NutriPulseController(userManager)
{
    /// <summary>Get the full message history of the current user's support conversation.</summary>
    /// <remarks>
    /// Messages are ordered chronologically (oldest first).
    /// Use <c>senderIsAdmin</c> to distinguish who wrote each message:
    /// <c>false</c> = the user, <c>true</c> = the admin.
    /// </remarks>
    /// <response code="200">Returns the ordered list of messages (may be empty).</response>
    /// <response code="401">Missing or invalid JWT token.</response>
    [HttpGet("messages")]
    [ProducesResponseType(typeof(IReadOnlyList<ChatMessageResponse>), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<IReadOnlyList<ChatMessageResponse>>> GetMessages()
    {
        var messages = await chatRepository.GetConversationAsync(GetUserId());
        return Ok(messages.Adapt<IReadOnlyList<ChatMessageResponse>>());
    }

    /// <summary>Send a text message to the admin.</summary>
    /// <remarks>
    /// After the message is persisted the server pushes it in real time to any
    /// connected admin via SignalR (<c>ReceiveMessage</c> event on the <c>/hubs/chat</c> hub).
    /// </remarks>
    /// <param name="request">The message content (max 2 000 characters).</param>
    /// <response code="201">Message sent. Returns the saved message.</response>
    /// <response code="400">Validation failed (e.g. empty or too-long content).</response>
    /// <response code="401">Missing or invalid JWT token.</response>
    [HttpPost("messages")]
    [ProducesResponseType(typeof(ChatMessageResponse), StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    public async Task<ActionResult<ChatMessageResponse>> SendMessage(SendMessageRequest request)
    {
        var message = await chatRepository.AddMessageAsync(GetUserId(), senderIsAdmin: false, request.Content);
        var response = message.Adapt<ChatMessageResponse>();

        await hubContext.Clients
            .Group(ChatHub.AdminGroup)
            .SendAsync("ReceiveMessage", GetUserId(), response);

        return CreatedAtAction(nameof(GetMessages), response);
    }
}
