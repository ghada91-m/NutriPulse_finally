using Microsoft.AspNetCore.Identity;
using NutriPulse.Constants;
using NutriPulse.Enums;
using NutriPulse.Models;

namespace NutriPulse.Data.Seeders;

public sealed class UserSeeder(UserManager<ApplicationUser> userManager) : ISeeder
{
    // Runs after RoleSeeder so roles exist when users are assigned to them
    public int Order => 2;

    public async Task SeedAsync(CancellationToken cancellationToken = default)
    {
        // Admin + base user
        await SeedUserAsync("admin@nutripulse.local",  "admin",   30, "Admin@12345", [AppRoles.Admin, AppRoles.User]);
        await SeedUserAsync("user@nutripulse.local",   "user",    24, "User@12345",  [AppRoles.User]);

        // Weight Loss — 4 users (2 F, 2 M)
        await SeedUserAsync("sarah@nutripulse.local",  "sarah",   26, "User@12345", [AppRoles.User], Gender.Female, Goal.WeightLoss,  78m, 162m);
        await SeedUserAsync("emily@nutripulse.local",  "emily",   31, "User@12345", [AppRoles.User], Gender.Female, Goal.WeightLoss,  82m, 168m);
        await SeedUserAsync("james@nutripulse.local",  "james",   29, "User@12345", [AppRoles.User], Gender.Male,   Goal.WeightLoss,  95m, 180m);
        await SeedUserAsync("linda@nutripulse.local",  "linda",   45, "User@12345", [AppRoles.User], Gender.Female, Goal.WeightLoss,  70m, 158m);

        // Maintenance — 3 users (2 M, 1 F)
        await SeedUserAsync("david@nutripulse.local",  "david",   33, "User@12345", [AppRoles.User], Gender.Male,   Goal.Maintenance, 80m, 176m);
        await SeedUserAsync("rachel@nutripulse.local", "rachel",  27, "User@12345", [AppRoles.User], Gender.Female, Goal.Maintenance, 60m, 170m);
        await SeedUserAsync("michael@nutripulse.local","michael", 38, "User@12345", [AppRoles.User], Gender.Male,   Goal.Maintenance, 85m, 182m);

        // Weight Gain — 3 users (2 M, 1 F)
        await SeedUserAsync("tom@nutripulse.local",    "tom",     22, "User@12345", [AppRoles.User], Gender.Male,   Goal.WeightGain,  62m, 175m);
        await SeedUserAsync("kevin@nutripulse.local",  "kevin",   19, "User@12345", [AppRoles.User], Gender.Male,   Goal.WeightGain,  58m, 172m);
        await SeedUserAsync("jessica@nutripulse.local","jessica", 24, "User@12345", [AppRoles.User], Gender.Female, Goal.WeightGain,  50m, 163m);
    }

    private async Task SeedUserAsync(
        string email,
        string userName,
        int age,
        string password,
        IReadOnlyCollection<string> roles,
        Gender? gender = null,
        Goal? goal = null,
        decimal? weightKg = null,
        decimal? heightCm = null)
    {
        var user = await userManager.FindByEmailAsync(email);

        if (user is null)
        {
            user = new ApplicationUser
            {
                UserName      = userName,
                Email         = email,
                EmailConfirmed = true,
                Age           = age,
                Gender        = gender,
                Goal          = goal,
                WeightKg      = weightKg,
                HeightCm      = heightCm,
            };

            var createResult = await userManager.CreateAsync(user, password);
            EnsureSucceeded(createResult, $"creating user '{email}'");
        }

        foreach (var role in roles)
        {
            if (await userManager.IsInRoleAsync(user, role))
                continue;

            var roleResult = await userManager.AddToRoleAsync(user, role);
            EnsureSucceeded(roleResult, $"assigning role '{role}' to '{email}'");
        }
    }

    private static void EnsureSucceeded(IdentityResult result, string operation)
    {
        if (result.Succeeded) return;
        var errors = string.Join("; ", result.Errors.Select(e => e.Description));
        throw new InvalidOperationException($"Seeding failed while {operation}. {errors}");
    }
}
