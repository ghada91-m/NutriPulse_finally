using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using NutriPulse.Enums;
using NutriPulse.Models;

namespace NutriPulse.Data.Configurations;

public sealed class DietaryPlanConfiguration : IEntityTypeConfiguration<DietaryPlan>
{
    public void Configure(EntityTypeBuilder<DietaryPlan> builder)
    {
        builder.HasKey(p => p.Id);
        builder.Property(p => p.Name).IsRequired().HasMaxLength(200);
        builder.Property(p => p.Description).HasMaxLength(1000);

        builder.HasData(
            new DietaryPlan
            {
                Id = 1,
                Name = "Low-Calorie Weight Loss",
                Description = "A structured low-calorie plan designed for steady weight loss through clean, nutrient-dense meals that keep you satisfied.",
                Goal = Goal.WeightLoss,
                CaloriesMin = 1000,
                CaloriesMax = 1599
            },
            new DietaryPlan
            {
                Id = 2,
                Name = "Moderate Deficit Plan",
                Description = "A moderate calorie deficit plan balancing hunger control with sufficient energy for daily activities while promoting consistent weight loss.",
                Goal = Goal.WeightLoss,
                CaloriesMin = 1600,
                CaloriesMax = 1999
            },
            new DietaryPlan
            {
                Id = 3,
                Name = "Active Weight Loss Plan",
                Description = "A higher-calorie weight loss plan for active individuals who need more fuel while still maintaining a caloric deficit for fat loss.",
                Goal = Goal.WeightLoss,
                CaloriesMin = 2000,
                CaloriesMax = 2499
            },
            new DietaryPlan
            {
                Id = 4,
                Name = "Balanced Maintenance Plan",
                Description = "A well-rounded maintenance plan providing balanced nutrition to sustain current weight with a variety of wholesome foods.",
                Goal = Goal.Maintenance,
                CaloriesMin = 1500,
                CaloriesMax = 2099
            },
            new DietaryPlan
            {
                Id = 5,
                Name = "Active Maintenance Plan",
                Description = "A maintenance plan for moderately active individuals, providing ample energy through nutrient-rich meals to support an active lifestyle.",
                Goal = Goal.Maintenance,
                CaloriesMin = 2100,
                CaloriesMax = 2599
            },
            new DietaryPlan
            {
                Id = 6,
                Name = "Athletic Maintenance Plan",
                Description = "A high-calorie maintenance plan for highly active or athletic individuals, with generous portions to fuel performance and recovery.",
                Goal = Goal.Maintenance,
                CaloriesMin = 2600,
                CaloriesMax = 3199
            },
            new DietaryPlan
            {
                Id = 7,
                Name = "Lean Bulk Plan",
                Description = "A clean surplus plan designed to build lean muscle mass with high-protein, calorie-dense meals while minimising fat gain.",
                Goal = Goal.WeightGain,
                CaloriesMin = 2200,
                CaloriesMax = 2799
            },
            new DietaryPlan
            {
                Id = 8,
                Name = "Muscle Building Plan",
                Description = "An aggressive mass-building plan with substantial protein and carbohydrate intake to support serious muscle growth and strength gains.",
                Goal = Goal.WeightGain,
                CaloriesMin = 2800,
                CaloriesMax = 3399
            },
            new DietaryPlan
            {
                Id = 9,
                Name = "High-Calorie Gain Plan",
                Description = "A maximum-calorie plan for hard gainers and high-performance athletes, featuring large, energy-dense meals to drive significant weight and muscle gain.",
                Goal = Goal.WeightGain,
                CaloriesMin = 3400,
                CaloriesMax = 9999
            }
        );
    }
}
