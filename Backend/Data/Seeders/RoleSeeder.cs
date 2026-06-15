using Microsoft.AspNetCore.Identity;
using NutriPulse.Constants;

namespace NutriPulse.Data.Seeders;

public sealed class RoleSeeder(RoleManager<IdentityRole> roleManager) : ISeeder
{
    public int Order => 1;

    public async Task SeedAsync(CancellationToken cancellationToken = default)
    {
        foreach (var roleName in AppRoles.All)
        {
            if (await roleManager.RoleExistsAsync(roleName))
                continue;

            var result = await roleManager.CreateAsync(new IdentityRole(roleName));
            EnsureSucceeded(result, $"creating role '{roleName}'");
        }
    }

    private static void EnsureSucceeded(IdentityResult result, string operation)
    {
        if (result.Succeeded) return;
        var errors = string.Join("; ", result.Errors.Select(e => e.Description));
        throw new InvalidOperationException($"Seeding failed while {operation}. {errors}");
    }
}
