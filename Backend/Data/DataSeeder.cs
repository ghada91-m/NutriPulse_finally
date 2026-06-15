using Microsoft.EntityFrameworkCore;
using NutriPulse.Data.Seeders;

namespace NutriPulse.Data;

public sealed class DataSeeder
{
    private readonly ApplicationDbContext _db;
    private readonly IEnumerable<ISeeder> _seeders;

    public DataSeeder(ApplicationDbContext db, IEnumerable<ISeeder> seeders)
    {
        _db = db;
        _seeders = seeders;
    }

    public async Task SeedAsync(CancellationToken cancellationToken = default)
    {
        await EnsureDatabaseReadyAsync(cancellationToken);

        foreach (var seeder in _seeders.OrderBy(s => s.Order))
        {
            await seeder.SeedAsync(cancellationToken);
        }
    }

    private async Task EnsureDatabaseReadyAsync(CancellationToken cancellationToken)
    {
        var hasMigrations = _db.Database.GetMigrations().Any();

        if (hasMigrations)
        {
            await _db.Database.MigrateAsync(cancellationToken);
            return;
        }

        await _db.Database.EnsureCreatedAsync(cancellationToken);
    }
}
