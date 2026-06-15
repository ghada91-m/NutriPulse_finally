using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using NutriPulse.Models;

namespace NutriPulse.Data.Configurations;

public sealed class IngredientConfiguration : IEntityTypeConfiguration<Ingredient>
{
    public void Configure(EntityTypeBuilder<Ingredient> builder)
    {
        builder.Property(ingredient => ingredient.ProteinPer100g).HasPrecision(5, 2);
        builder.Property(ingredient => ingredient.CarbsPer100g).HasPrecision(5, 2);

        builder.Property(ingredient => ingredient.Barcode).HasMaxLength(50);

        // Unique index on Barcode, filtered to non-null rows only
        builder.HasIndex(ingredient => ingredient.Barcode)
               .IsUnique()
               .HasFilter("[Barcode] IS NOT NULL");
    }
}
