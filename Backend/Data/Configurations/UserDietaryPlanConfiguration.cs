using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using NutriPulse.Models;

namespace NutriPulse.Data.Configurations;

public sealed class UserDietaryPlanConfiguration : IEntityTypeConfiguration<UserDietaryPlan>
{
    public void Configure(EntityTypeBuilder<UserDietaryPlan> builder)
    {
        builder.HasKey(udp => udp.UserId);

        builder.HasOne(udp => udp.User)
            .WithOne(u => u.AssignedPlan)
            .HasForeignKey<UserDietaryPlan>(udp => udp.UserId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(udp => udp.DietaryPlan)
            .WithMany(dp => dp.UserAssignments)
            .HasForeignKey(udp => udp.DietaryPlanId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
