using System.Security.Claims;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using NutriPulse.Models;

namespace NutriPulse.Controllers;

public abstract class NutriPulseController : ControllerBase
{
    protected readonly UserManager<ApplicationUser> _userManager;

    protected NutriPulseController(UserManager<ApplicationUser> userManager)
    {
        _userManager = userManager;
    }

    protected string GetUserId() => User.FindFirstValue(ClaimTypes.NameIdentifier)!;

    protected Task<ApplicationUser?> GetCurrentUserAsync() => _userManager.FindByIdAsync(GetUserId());
}
