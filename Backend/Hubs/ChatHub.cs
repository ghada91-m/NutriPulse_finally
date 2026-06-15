using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.SignalR;
using NutriPulse.Constants;
using NutriPulse.Models;

namespace NutriPulse.Hubs;

[Authorize]
public sealed class ChatHub(UserManager<ApplicationUser> userManager) : Hub
{
    /// <summary>Group name for the admin connection(s).</summary>
    public const string AdminGroup = "admin";

    /// <summary>Returns the SignalR group name for a given user.</summary>
    public static string UserGroup(string userId) => $"user_{userId}";

    public override async Task OnConnectedAsync()
    {
        var userId = Context.UserIdentifier!;
        var user = await userManager.FindByIdAsync(userId);

        if (user is not null && await userManager.IsInRoleAsync(user, AppRoles.Admin))
            await Groups.AddToGroupAsync(Context.ConnectionId, AdminGroup);
        else
            await Groups.AddToGroupAsync(Context.ConnectionId, UserGroup(userId));

        await base.OnConnectedAsync();
    }
}
