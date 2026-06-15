using Microsoft.AspNetCore.Identity.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore;
using NutriPulse.Models;

namespace NutriPulse.Data;

public sealed class ApplicationDbContext(DbContextOptions<ApplicationDbContext> options)
    : IdentityDbContext<ApplicationUser>(options)
{
    public DbSet<DailyLog> DailyLogs => Set<DailyLog>();
    public DbSet<Meal> Meals => Set<Meal>();
    public DbSet<Ingredient> Ingredients => Set<Ingredient>();
    public DbSet<MealIngredient> MealIngredients => Set<MealIngredient>();
    public DbSet<Reminder> Reminders => Set<Reminder>();
    public DbSet<DietaryPlan> DietaryPlans => Set<DietaryPlan>();
    public DbSet<PlanMeal> PlanMeals => Set<PlanMeal>();
    public DbSet<UserDietaryPlan> UserDietaryPlans => Set<UserDietaryPlan>();
    public DbSet<ChatMessage> ChatMessages => Set<ChatMessage>();

    protected override void OnModelCreating(ModelBuilder builder)
    {
        base.OnModelCreating(builder);
        builder.ApplyConfigurationsFromAssembly(typeof(ApplicationDbContext).Assembly);
    }
}
