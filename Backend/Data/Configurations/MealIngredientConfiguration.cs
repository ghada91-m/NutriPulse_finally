using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using NutriPulse.Models;

namespace NutriPulse.Data.Configurations;

public sealed class MealIngredientConfiguration : IEntityTypeConfiguration<MealIngredient>
{
    public void Configure(EntityTypeBuilder<MealIngredient> builder)
    {
        builder.Property(item => item.QuantityGrams).HasPrecision(7, 2);
    }
}
