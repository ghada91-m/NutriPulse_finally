using Microsoft.EntityFrameworkCore;
using NutriPulse.Models;

namespace NutriPulse.Data.Seeders;

public sealed class IngredientSeeder(ApplicationDbContext db) : ISeeder
{
    public int Order => 3;

    public async Task SeedAsync(CancellationToken cancellationToken = default)
    {
        if (await db.Ingredients.AnyAsync(cancellationToken))
            return;

        var ingredients = new List<Ingredient>
        {
            // ── Poultry & Meat ──────────────────────────────────────────────
            new() { Name = "Chicken Breast (cooked)",    ProteinPer100g = 31.0m, CarbsPer100g = 0.0m  },
            new() { Name = "Turkey Breast (cooked)",     ProteinPer100g = 29.0m, CarbsPer100g = 0.0m  },
            new() { Name = "Ground Beef 80/20 (cooked)", ProteinPer100g = 26.0m, CarbsPer100g = 0.0m  },
            new() { Name = "Beef Steak (cooked)",        ProteinPer100g = 27.0m, CarbsPer100g = 0.0m  },
            new() { Name = "Lamb (cooked)",              ProteinPer100g = 25.0m, CarbsPer100g = 0.0m  },

            // ── Seafood ─────────────────────────────────────────────────────
            new() { Name = "Salmon (cooked)",            ProteinPer100g = 25.0m, CarbsPer100g = 0.0m  },
            new() { Name = "Tuna (canned in water)",     ProteinPer100g = 25.0m, CarbsPer100g = 0.0m  },
            new() { Name = "Shrimp (cooked)",            ProteinPer100g = 24.0m, CarbsPer100g = 0.2m  },
            new() { Name = "Tilapia (cooked)",           ProteinPer100g = 26.0m, CarbsPer100g = 0.0m  },

            // ── Eggs & Dairy ─────────────────────────────────────────────────
            new() { Name = "Whole Egg (raw)",            ProteinPer100g = 13.0m, CarbsPer100g = 0.7m  },
            new() { Name = "Egg White (raw)",            ProteinPer100g = 11.0m, CarbsPer100g = 0.7m  },
            new() { Name = "Whole Milk",                 ProteinPer100g = 3.2m,  CarbsPer100g = 4.8m  },
            new() { Name = "Greek Yogurt (plain)",       ProteinPer100g = 9.0m,  CarbsPer100g = 4.0m  },
            new() { Name = "Cottage Cheese",             ProteinPer100g = 11.0m, CarbsPer100g = 3.0m  },
            new() { Name = "Cheddar Cheese",             ProteinPer100g = 25.0m, CarbsPer100g = 1.3m  },
            new() { Name = "Mozzarella Cheese",          ProteinPer100g = 22.0m, CarbsPer100g = 2.2m  },

            // ── Grains & Starches ────────────────────────────────────────────
            new() { Name = "White Rice (cooked)",        ProteinPer100g = 2.7m,  CarbsPer100g = 28.0m },
            new() { Name = "Brown Rice (cooked)",        ProteinPer100g = 2.6m,  CarbsPer100g = 23.0m },
            new() { Name = "Oats (dry)",                 ProteinPer100g = 17.0m, CarbsPer100g = 66.0m },
            new() { Name = "White Bread",                ProteinPer100g = 9.0m,  CarbsPer100g = 49.0m },
            new() { Name = "Whole Wheat Bread",          ProteinPer100g = 13.0m, CarbsPer100g = 41.0m },
            new() { Name = "Pasta (cooked)",             ProteinPer100g = 5.0m,  CarbsPer100g = 25.0m },
            new() { Name = "Quinoa (cooked)",            ProteinPer100g = 4.4m,  CarbsPer100g = 21.0m },
            new() { Name = "White Potato (boiled)",      ProteinPer100g = 2.0m,  CarbsPer100g = 17.0m },
            new() { Name = "Sweet Potato (boiled)",      ProteinPer100g = 1.6m,  CarbsPer100g = 20.0m },

            // ── Legumes ──────────────────────────────────────────────────────
            new() { Name = "Lentils (cooked)",           ProteinPer100g = 9.0m,  CarbsPer100g = 20.0m },
            new() { Name = "Chickpeas (cooked)",         ProteinPer100g = 9.0m,  CarbsPer100g = 27.0m },
            new() { Name = "Black Beans (cooked)",       ProteinPer100g = 8.9m,  CarbsPer100g = 24.0m },
            new() { Name = "Kidney Beans (cooked)",      ProteinPer100g = 8.7m,  CarbsPer100g = 22.0m },

            // ── Vegetables ───────────────────────────────────────────────────
            new() { Name = "Broccoli (raw)",             ProteinPer100g = 2.8m,  CarbsPer100g = 7.0m  },
            new() { Name = "Spinach (raw)",              ProteinPer100g = 2.9m,  CarbsPer100g = 3.6m  },
            new() { Name = "Tomato (raw)",               ProteinPer100g = 0.9m,  CarbsPer100g = 3.9m  },
            new() { Name = "Cucumber (raw)",             ProteinPer100g = 0.7m,  CarbsPer100g = 3.6m  },
            new() { Name = "Carrot (raw)",               ProteinPer100g = 0.9m,  CarbsPer100g = 10.0m },
            new() { Name = "Bell Pepper (raw)",          ProteinPer100g = 1.0m,  CarbsPer100g = 6.0m  },
            new() { Name = "Onion (raw)",                ProteinPer100g = 1.1m,  CarbsPer100g = 9.3m  },
            new() { Name = "Lettuce (raw)",              ProteinPer100g = 1.4m,  CarbsPer100g = 2.9m  },
            new() { Name = "Zucchini (raw)",             ProteinPer100g = 1.2m,  CarbsPer100g = 3.1m  },
            new() { Name = "Mushrooms (raw)",            ProteinPer100g = 3.1m,  CarbsPer100g = 3.3m  },

            // ── Fruits ───────────────────────────────────────────────────────
            new() { Name = "Banana",                     ProteinPer100g = 1.1m,  CarbsPer100g = 23.0m },
            new() { Name = "Apple",                      ProteinPer100g = 0.3m,  CarbsPer100g = 14.0m },
            new() { Name = "Orange",                     ProteinPer100g = 0.9m,  CarbsPer100g = 12.0m },
            new() { Name = "Strawberries",               ProteinPer100g = 0.8m,  CarbsPer100g = 7.7m  },
            new() { Name = "Blueberries",                ProteinPer100g = 0.7m,  CarbsPer100g = 14.0m },
            new() { Name = "Avocado",                    ProteinPer100g = 2.0m,  CarbsPer100g = 9.0m  },

            // ── Nuts & Seeds ─────────────────────────────────────────────────
            new() { Name = "Almonds",                    ProteinPer100g = 21.0m, CarbsPer100g = 22.0m },
            new() { Name = "Walnuts",                    ProteinPer100g = 15.0m, CarbsPer100g = 14.0m },
            new() { Name = "Peanuts",                    ProteinPer100g = 26.0m, CarbsPer100g = 16.0m },
            new() { Name = "Peanut Butter",              ProteinPer100g = 25.0m, CarbsPer100g = 20.0m },
            new() { Name = "Chia Seeds",                 ProteinPer100g = 17.0m, CarbsPer100g = 42.0m },
            new() { Name = "Sunflower Seeds",            ProteinPer100g = 21.0m, CarbsPer100g = 20.0m },

            // ── Oils & Other ─────────────────────────────────────────────────
            new() { Name = "Olive Oil",                  ProteinPer100g = 0.0m,  CarbsPer100g = 0.0m  },
            new() { Name = "Butter",                     ProteinPer100g = 0.9m,  CarbsPer100g = 0.1m  },
            new() { Name = "Honey",                      ProteinPer100g = 0.3m,  CarbsPer100g = 82.0m },

            // -- More Poultry & Meat ------------------------------------------
            new() { Name = "Chicken Thigh (cooked)",     ProteinPer100g = 26.0m, CarbsPer100g = 0.0m  },
            new() { Name = "Ground Turkey (cooked)",     ProteinPer100g = 27.0m, CarbsPer100g = 0.0m  },
            new() { Name = "Pork Tenderloin (cooked)",   ProteinPer100g = 26.0m, CarbsPer100g = 0.0m  },
            new() { Name = "Pork Chop (cooked)",         ProteinPer100g = 24.0m, CarbsPer100g = 0.0m  },
            new() { Name = "Bacon (cooked)",             ProteinPer100g = 37.0m, CarbsPer100g = 0.6m  },
            new() { Name = "Ham (cooked)",               ProteinPer100g = 20.0m, CarbsPer100g = 1.5m  },
            new() { Name = "Beef Liver (cooked)",        ProteinPer100g = 29.0m, CarbsPer100g = 4.0m  },

            // -- More Seafood -------------------------------------------------
            new() { Name = "Cod (cooked)",               ProteinPer100g = 23.0m, CarbsPer100g = 0.0m  },
            new() { Name = "Sardines (canned in oil)",   ProteinPer100g = 25.0m, CarbsPer100g = 0.0m  },
            new() { Name = "Scallops (cooked)",          ProteinPer100g = 24.0m, CarbsPer100g = 3.2m  },
            new() { Name = "Halibut (cooked)",           ProteinPer100g = 23.0m, CarbsPer100g = 0.0m  },
            new() { Name = "Mackerel (cooked)",          ProteinPer100g = 24.0m, CarbsPer100g = 0.0m  },

            // -- More Eggs & Dairy --------------------------------------------
            new() { Name = "Skim Milk",                  ProteinPer100g = 3.4m,  CarbsPer100g = 5.0m  },
            new() { Name = "Ricotta Cheese",             ProteinPer100g = 11.0m, CarbsPer100g = 3.0m  },
            new() { Name = "Parmesan Cheese",            ProteinPer100g = 36.0m, CarbsPer100g = 3.2m  },
            new() { Name = "Feta Cheese",                ProteinPer100g = 14.0m, CarbsPer100g = 4.0m  },
            new() { Name = "Cream Cheese",               ProteinPer100g = 6.2m,  CarbsPer100g = 4.1m  },
            new() { Name = "Whey Protein Powder",        ProteinPer100g = 80.0m, CarbsPer100g = 4.0m  },

            // -- More Grains & Starches ---------------------------------------
            new() { Name = "Basmati Rice (cooked)",      ProteinPer100g = 2.7m,  CarbsPer100g = 25.0m },
            new() { Name = "Bulgur (cooked)",            ProteinPer100g = 3.1m,  CarbsPer100g = 18.0m },
            new() { Name = "Couscous (cooked)",          ProteinPer100g = 3.8m,  CarbsPer100g = 23.0m },
            new() { Name = "Rye Bread",                  ProteinPer100g = 9.0m,  CarbsPer100g = 48.0m },
            new() { Name = "Pita Bread",                 ProteinPer100g = 9.1m,  CarbsPer100g = 55.0m },
            new() { Name = "Granola",                    ProteinPer100g = 12.0m, CarbsPer100g = 60.0m },

            // -- More Legumes -------------------------------------------------
            new() { Name = "Edamame (cooked)",           ProteinPer100g = 11.0m, CarbsPer100g = 8.0m  },
            new() { Name = "Soybeans (cooked)",          ProteinPer100g = 17.0m, CarbsPer100g = 10.0m },
            new() { Name = "Tofu (firm)",                ProteinPer100g = 8.0m,  CarbsPer100g = 2.0m  },
            new() { Name = "Tempeh",                     ProteinPer100g = 19.0m, CarbsPer100g = 9.0m  },
            new() { Name = "Green Peas (cooked)",        ProteinPer100g = 5.4m,  CarbsPer100g = 14.0m },

            // -- More Vegetables ----------------------------------------------
            new() { Name = "Cauliflower (raw)",          ProteinPer100g = 1.9m,  CarbsPer100g = 5.0m  },
            new() { Name = "Kale (raw)",                 ProteinPer100g = 2.9m,  CarbsPer100g = 9.0m  },
            new() { Name = "Brussels Sprouts (cooked)",  ProteinPer100g = 2.5m,  CarbsPer100g = 10.0m },
            new() { Name = "Asparagus (cooked)",         ProteinPer100g = 2.4m,  CarbsPer100g = 3.7m  },
            new() { Name = "Green Beans (cooked)",       ProteinPer100g = 1.8m,  CarbsPer100g = 7.0m  },
            new() { Name = "Celery (raw)",               ProteinPer100g = 0.7m,  CarbsPer100g = 3.0m  },
            new() { Name = "Cabbage (raw)",              ProteinPer100g = 1.3m,  CarbsPer100g = 5.8m  },
            new() { Name = "Beets (cooked)",             ProteinPer100g = 1.7m,  CarbsPer100g = 10.0m },
            new() { Name = "Corn (cooked)",              ProteinPer100g = 3.3m,  CarbsPer100g = 19.0m },
            new() { Name = "Eggplant (cooked)",          ProteinPer100g = 0.8m,  CarbsPer100g = 9.0m  },

            // -- More Fruits --------------------------------------------------
            new() { Name = "Mango",                      ProteinPer100g = 0.8m,  CarbsPer100g = 15.0m },
            new() { Name = "Pineapple",                  ProteinPer100g = 0.5m,  CarbsPer100g = 13.0m },
            new() { Name = "Grapes",                     ProteinPer100g = 0.7m,  CarbsPer100g = 18.0m },
            new() { Name = "Watermelon",                 ProteinPer100g = 0.6m,  CarbsPer100g = 8.0m  },
            new() { Name = "Peach",                      ProteinPer100g = 0.9m,  CarbsPer100g = 10.0m },
            new() { Name = "Pear",                       ProteinPer100g = 0.4m,  CarbsPer100g = 15.0m },
            new() { Name = "Kiwi",                       ProteinPer100g = 1.1m,  CarbsPer100g = 15.0m },
            new() { Name = "Grapefruit",                 ProteinPer100g = 0.8m,  CarbsPer100g = 11.0m },
            new() { Name = "Cherries",                   ProteinPer100g = 1.0m,  CarbsPer100g = 16.0m },
            new() { Name = "Dates",                      ProteinPer100g = 2.5m,  CarbsPer100g = 75.0m },

            // -- More Nuts & Seeds --------------------------------------------
            new() { Name = "Cashews",                    ProteinPer100g = 18.0m, CarbsPer100g = 30.0m },
            new() { Name = "Pistachios",                 ProteinPer100g = 20.0m, CarbsPer100g = 28.0m },
            new() { Name = "Pecans",                     ProteinPer100g = 9.2m,  CarbsPer100g = 14.0m },
            new() { Name = "Hemp Seeds",                 ProteinPer100g = 32.0m, CarbsPer100g = 8.7m  },
            new() { Name = "Flaxseeds",                  ProteinPer100g = 18.0m, CarbsPer100g = 29.0m },
            new() { Name = "Pumpkin Seeds",              ProteinPer100g = 30.0m, CarbsPer100g = 11.0m },
            new() { Name = "Sesame Seeds",               ProteinPer100g = 18.0m, CarbsPer100g = 23.0m },

            // -- More Oils & Condiments ---------------------------------------
            new() { Name = "Coconut Oil",                ProteinPer100g = 0.0m,  CarbsPer100g = 0.0m  },
            new() { Name = "Avocado Oil",                ProteinPer100g = 0.0m,  CarbsPer100g = 0.0m  },
            new() { Name = "Mayonnaise",                 ProteinPer100g = 1.0m,  CarbsPer100g = 0.6m  },
            new() { Name = "Tahini",                     ProteinPer100g = 17.0m, CarbsPer100g = 26.0m },
            new() { Name = "Hummus",                     ProteinPer100g = 8.0m,  CarbsPer100g = 14.0m },
        };

        await db.Ingredients.AddRangeAsync(ingredients, cancellationToken);
        await db.SaveChangesAsync(cancellationToken);
    }
}
