using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using NutriPulse.Models;

namespace NutriPulse.Data.Configurations;

public sealed class DailyLogConfiguration : IEntityTypeConfiguration<DailyLog>
{
    public void Configure(EntityTypeBuilder<DailyLog> builder)
    {
        builder.Property(log => log.SleepHours).HasPrecision(4, 2);
    }
}
