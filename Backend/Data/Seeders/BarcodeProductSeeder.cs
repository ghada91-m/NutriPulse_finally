using Microsoft.EntityFrameworkCore;
using NutriPulse.Models;

namespace NutriPulse.Data.Seeders;

public sealed class BarcodeProductSeeder(ApplicationDbContext db) : ISeeder
{
    public int Order => 4;

    public async Task SeedAsync(CancellationToken cancellationToken = default)
    {
        var products = new List<Ingredient>
        {
            // ── Dairy ────────────────────────────────────────────────────────────
            new() { Barcode = "PRD-1001", Name = "Milk",                ProteinPer100g = 3.4m,  CarbsPer100g = 4.8m  },
            new() { Barcode = "PRD-1006", Name = "Greek Yogurt",        ProteinPer100g = 10.0m, CarbsPer100g = 3.6m  },
            new() { Barcode = "PRD-1007", Name = "Cheddar Cheese",      ProteinPer100g = 24.9m, CarbsPer100g = 1.3m  },
            new() { Barcode = "PRD-1008", Name = "Butter",              ProteinPer100g = 0.9m,  CarbsPer100g = 0.1m  },
            new() { Barcode = "PRD-1009", Name = "Cream Cheese",        ProteinPer100g = 6.0m,  CarbsPer100g = 4.1m  },
            new() { Barcode = "PRD-1010", Name = "Mozzarella",          ProteinPer100g = 22.0m, CarbsPer100g = 2.2m  },
            new() { Barcode = "PRD-1011", Name = "Almond Milk",         ProteinPer100g = 0.4m,  CarbsPer100g = 3.0m  },
            new() { Barcode = "PRD-1012", Name = "Soy Milk",            ProteinPer100g = 3.3m,  CarbsPer100g = 2.9m  },

            // ── Bakery & Grains ───────────────────────────────────────────────
            new() { Barcode = "PRD-1002", Name = "Bread",               ProteinPer100g = 9.0m,  CarbsPer100g = 49.0m },
            new() { Barcode = "PRD-1013", Name = "Whole Wheat Bread",   ProteinPer100g = 13.0m, CarbsPer100g = 41.0m },
            new() { Barcode = "PRD-1014", Name = "Oats",                ProteinPer100g = 17.0m, CarbsPer100g = 66.0m },
            new() { Barcode = "PRD-1015", Name = "Cornflakes",          ProteinPer100g = 7.0m,  CarbsPer100g = 84.0m },
            new() { Barcode = "PRD-1016", Name = "Pasta (dry)",         ProteinPer100g = 13.0m, CarbsPer100g = 72.0m },
            new() { Barcode = "PRD-1017", Name = "White Rice (dry)",    ProteinPer100g = 7.0m,  CarbsPer100g = 80.0m },
            new() { Barcode = "PRD-1018", Name = "Crackers",            ProteinPer100g = 8.0m,  CarbsPer100g = 65.0m },
            new() { Barcode = "PRD-1019", Name = "Pretzels",            ProteinPer100g = 9.0m,  CarbsPer100g = 75.0m },

            // ── Beverages ─────────────────────────────────────────────────────
            new() { Barcode = "PRD-1003", Name = "Water Bottle",        ProteinPer100g = 0.0m,  CarbsPer100g = 0.0m  },
            new() { Barcode = "PRD-1004", Name = "Coffee",              ProteinPer100g = 0.2m,  CarbsPer100g = 0.0m  },
            new() { Barcode = "PRD-1020", Name = "Orange Juice",        ProteinPer100g = 0.7m,  CarbsPer100g = 10.4m },
            new() { Barcode = "PRD-1021", Name = "Apple Juice",         ProteinPer100g = 0.1m,  CarbsPer100g = 11.7m },
            new() { Barcode = "PRD-1022", Name = "Coca-Cola",           ProteinPer100g = 0.0m,  CarbsPer100g = 10.6m },
            new() { Barcode = "PRD-1023", Name = "Energy Drink",        ProteinPer100g = 0.0m,  CarbsPer100g = 11.0m },
            new() { Barcode = "PRD-1024", Name = "Coconut Water",       ProteinPer100g = 0.7m,  CarbsPer100g = 9.3m  },
            new() { Barcode = "PRD-1025", Name = "Green Tea",           ProteinPer100g = 0.0m,  CarbsPer100g = 0.0m  },

            // ── Canned & Jarred ───────────────────────────────────────────────
            new() { Barcode = "PRD-1005", Name = "Beans Can",           ProteinPer100g = 8.9m,  CarbsPer100g = 24.0m },
            new() { Barcode = "PRD-1026", Name = "Tuna Can",            ProteinPer100g = 26.0m, CarbsPer100g = 0.0m  },
            new() { Barcode = "PRD-1027", Name = "Sardines Can",        ProteinPer100g = 24.6m, CarbsPer100g = 0.0m  },
            new() { Barcode = "PRD-1028", Name = "Salmon Can",          ProteinPer100g = 20.0m, CarbsPer100g = 0.0m  },
            new() { Barcode = "PRD-1029", Name = "Tomato Sauce",        ProteinPer100g = 1.6m,  CarbsPer100g = 7.4m  },
            new() { Barcode = "PRD-1030", Name = "Chickpeas Can",       ProteinPer100g = 8.9m,  CarbsPer100g = 27.0m },
            new() { Barcode = "PRD-1031", Name = "Corn Can",            ProteinPer100g = 3.3m,  CarbsPer100g = 18.7m },
            new() { Barcode = "PRD-1032", Name = "Tomato Soup",         ProteinPer100g = 1.8m,  CarbsPer100g = 8.0m  },
            new() { Barcode = "PRD-1033", Name = "Lentil Soup",         ProteinPer100g = 4.5m,  CarbsPer100g = 10.0m },

            // ── Condiments & Spreads ──────────────────────────────────────────
            new() { Barcode = "PRD-1034", Name = "Ketchup",             ProteinPer100g = 1.7m,  CarbsPer100g = 27.0m },
            new() { Barcode = "PRD-1035", Name = "Mayonnaise",          ProteinPer100g = 1.0m,  CarbsPer100g = 0.6m  },
            new() { Barcode = "PRD-1036", Name = "Mustard",             ProteinPer100g = 4.4m,  CarbsPer100g = 5.8m  },
            new() { Barcode = "PRD-1037", Name = "Soy Sauce",           ProteinPer100g = 10.0m, CarbsPer100g = 4.9m  },
            new() { Barcode = "PRD-1038", Name = "Olive Oil",           ProteinPer100g = 0.0m,  CarbsPer100g = 0.0m  },
            new() { Barcode = "PRD-1039", Name = "Peanut Butter",       ProteinPer100g = 25.0m, CarbsPer100g = 20.0m },
            new() { Barcode = "PRD-1040", Name = "Nutella",             ProteinPer100g = 6.3m,  CarbsPer100g = 57.5m },
            new() { Barcode = "PRD-1041", Name = "Honey",               ProteinPer100g = 0.3m,  CarbsPer100g = 82.0m },
            new() { Barcode = "PRD-1042", Name = "Jam",                 ProteinPer100g = 0.4m,  CarbsPer100g = 69.0m },

            // ── Snacks & Sweets ───────────────────────────────────────────────
            new() { Barcode = "PRD-1043", Name = "Potato Chips",        ProteinPer100g = 7.0m,  CarbsPer100g = 53.0m },
            new() { Barcode = "PRD-1044", Name = "Popcorn",             ProteinPer100g = 11.0m, CarbsPer100g = 74.0m },
            new() { Barcode = "PRD-1045", Name = "Dark Chocolate",      ProteinPer100g = 7.8m,  CarbsPer100g = 46.0m },
            new() { Barcode = "PRD-1046", Name = "Milk Chocolate Bar",  ProteinPer100g = 5.0m,  CarbsPer100g = 59.0m },
            new() { Barcode = "PRD-1047", Name = "Granola Bar",         ProteinPer100g = 5.0m,  CarbsPer100g = 64.0m },
            new() { Barcode = "PRD-1048", Name = "Protein Bar",         ProteinPer100g = 30.0m, CarbsPer100g = 45.0m },

            // ── Ready Meals ───────────────────────────────────────────────────
            new() { Barcode = "PRD-1049", Name = "Instant Noodles",     ProteinPer100g = 10.0m, CarbsPer100g = 56.0m },
            new() { Barcode = "PRD-1050", Name = "Frozen Pizza",        ProteinPer100g = 11.0m, CarbsPer100g = 30.0m },

            // ── More Dairy ────────────────────────────────────────────────────
            new() { Barcode = "PRD-1051", Name = "Cottage Cheese",      ProteinPer100g = 11.0m, CarbsPer100g = 3.4m  },
            new() { Barcode = "PRD-1052", Name = "Sour Cream",          ProteinPer100g = 2.4m,  CarbsPer100g = 4.6m  },
            new() { Barcode = "PRD-1053", Name = "Whipped Cream",       ProteinPer100g = 2.1m,  CarbsPer100g = 12.0m },
            new() { Barcode = "PRD-1054", Name = "Parmesan Cheese",     ProteinPer100g = 38.0m, CarbsPer100g = 4.1m  },
            new() { Barcode = "PRD-1055", Name = "Feta Cheese",         ProteinPer100g = 14.0m, CarbsPer100g = 4.1m  },
            new() { Barcode = "PRD-1056", Name = "Condensed Milk",      ProteinPer100g = 7.9m,  CarbsPer100g = 54.0m },
            new() { Barcode = "PRD-1057", Name = "Evaporated Milk",     ProteinPer100g = 6.8m,  CarbsPer100g = 10.0m },

            // ── More Bakery & Grains ──────────────────────────────────────────
            new() { Barcode = "PRD-1058", Name = "Bagel",               ProteinPer100g = 10.0m, CarbsPer100g = 53.0m },
            new() { Barcode = "PRD-1059", Name = "Croissant",           ProteinPer100g = 8.0m,  CarbsPer100g = 46.0m },
            new() { Barcode = "PRD-1060", Name = "Tortilla",            ProteinPer100g = 8.0m,  CarbsPer100g = 50.0m },
            new() { Barcode = "PRD-1061", Name = "Quinoa (dry)",        ProteinPer100g = 14.0m, CarbsPer100g = 64.0m },
            new() { Barcode = "PRD-1062", Name = "Couscous (dry)",      ProteinPer100g = 13.0m, CarbsPer100g = 77.0m },
            new() { Barcode = "PRD-1063", Name = "Granola",             ProteinPer100g = 10.0m, CarbsPer100g = 64.0m },
            new() { Barcode = "PRD-1064", Name = "Rice Cakes",          ProteinPer100g = 8.0m,  CarbsPer100g = 82.0m },

            // ── More Beverages ────────────────────────────────────────────────
            new() { Barcode = "PRD-1065", Name = "Lemonade",            ProteinPer100g = 0.0m,  CarbsPer100g = 10.0m },
            new() { Barcode = "PRD-1066", Name = "Iced Tea",            ProteinPer100g = 0.0m,  CarbsPer100g = 9.0m  },
            new() { Barcode = "PRD-1067", Name = "Sports Drink",        ProteinPer100g = 0.0m,  CarbsPer100g = 6.0m  },
            new() { Barcode = "PRD-1068", Name = "Tonic Water",         ProteinPer100g = 0.0m,  CarbsPer100g = 9.0m  },
            new() { Barcode = "PRD-1069", Name = "Hot Chocolate",       ProteinPer100g = 3.5m,  CarbsPer100g = 20.0m },
            new() { Barcode = "PRD-1070", Name = "Fruit Smoothie",      ProteinPer100g = 1.0m,  CarbsPer100g = 13.0m },

            // ── Fresh Produce ─────────────────────────────────────────────────
            new() { Barcode = "PRD-1071", Name = "Banana",              ProteinPer100g = 1.1m,  CarbsPer100g = 23.0m },
            new() { Barcode = "PRD-1072", Name = "Apple",               ProteinPer100g = 0.3m,  CarbsPer100g = 14.0m },
            new() { Barcode = "PRD-1073", Name = "Orange",             ProteinPer100g = 0.9m,  CarbsPer100g = 12.0m },
            new() { Barcode = "PRD-1074", Name = "Strawberries",        ProteinPer100g = 0.7m,  CarbsPer100g = 7.7m  },
            new() { Barcode = "PRD-1075", Name = "Grapes",              ProteinPer100g = 0.7m,  CarbsPer100g = 18.0m },
            new() { Barcode = "PRD-1076", Name = "Tomato",              ProteinPer100g = 0.9m,  CarbsPer100g = 3.9m  },
            new() { Barcode = "PRD-1077", Name = "Carrot",              ProteinPer100g = 0.9m,  CarbsPer100g = 10.0m },
            new() { Barcode = "PRD-1078", Name = "Broccoli",            ProteinPer100g = 2.8m,  CarbsPer100g = 7.0m  },
            new() { Barcode = "PRD-1079", Name = "Spinach",             ProteinPer100g = 2.9m,  CarbsPer100g = 3.6m  },
            new() { Barcode = "PRD-1080", Name = "Potato",              ProteinPer100g = 2.0m,  CarbsPer100g = 17.0m },

            // ── Meat & Protein ────────────────────────────────────────────────
            new() { Barcode = "PRD-1081", Name = "Chicken Breast",      ProteinPer100g = 31.0m, CarbsPer100g = 0.0m  },
            new() { Barcode = "PRD-1082", Name = "Ground Beef",         ProteinPer100g = 26.0m, CarbsPer100g = 0.0m  },
            new() { Barcode = "PRD-1083", Name = "Pork Chop",           ProteinPer100g = 27.0m, CarbsPer100g = 0.0m  },
            new() { Barcode = "PRD-1084", Name = "Bacon",               ProteinPer100g = 37.0m, CarbsPer100g = 1.4m  },
            new() { Barcode = "PRD-1085", Name = "Sausage",             ProteinPer100g = 18.0m, CarbsPer100g = 1.9m  },
            new() { Barcode = "PRD-1086", Name = "Ham",                 ProteinPer100g = 18.0m, CarbsPer100g = 1.5m  },
            new() { Barcode = "PRD-1087", Name = "Eggs",                ProteinPer100g = 13.0m, CarbsPer100g = 1.1m  },
            new() { Barcode = "PRD-1088", Name = "Tofu",                ProteinPer100g = 8.0m,  CarbsPer100g = 1.9m  },

            // ── More Snacks & Sweets ──────────────────────────────────────────
            new() { Barcode = "PRD-1089", Name = "Cookies",             ProteinPer100g = 5.0m,  CarbsPer100g = 64.0m },
            new() { Barcode = "PRD-1090", Name = "Ice Cream",           ProteinPer100g = 3.5m,  CarbsPer100g = 24.0m },
            new() { Barcode = "PRD-1091", Name = "Gummy Bears",         ProteinPer100g = 6.9m,  CarbsPer100g = 77.0m },
            new() { Barcode = "PRD-1092", Name = "Trail Mix",           ProteinPer100g = 14.0m, CarbsPer100g = 45.0m },
            new() { Barcode = "PRD-1093", Name = "Almonds",             ProteinPer100g = 21.0m, CarbsPer100g = 22.0m },
            new() { Barcode = "PRD-1094", Name = "Cashews",             ProteinPer100g = 18.0m, CarbsPer100g = 30.0m },

            // ── More Condiments & Ready Meals ─────────────────────────────────
            new() { Barcode = "PRD-1095", Name = "Mac and Cheese",      ProteinPer100g = 12.0m, CarbsPer100g = 35.0m },
            new() { Barcode = "PRD-1096", Name = "Vegetable Soup",      ProteinPer100g = 3.0m,  CarbsPer100g = 9.0m  },
            new() { Barcode = "PRD-1097", Name = "Frozen Fries",        ProteinPer100g = 3.4m,  CarbsPer100g = 35.0m },
            new() { Barcode = "PRD-1098", Name = "BBQ Sauce",           ProteinPer100g = 1.0m,  CarbsPer100g = 41.0m },
            new() { Barcode = "PRD-1099", Name = "Salad Dressing",      ProteinPer100g = 1.0m,  CarbsPer100g = 12.0m },
            new() { Barcode = "PRD-1100", Name = "Hummus",              ProteinPer100g = 8.0m,  CarbsPer100g = 14.0m },
        };

        foreach (var product in products)
        {
            bool exists = await db.Ingredients
                .AnyAsync(i => i.Barcode == product.Barcode, cancellationToken);

            if (!exists)
            {
                await db.Ingredients.AddAsync(product, cancellationToken);
                await db.SaveChangesAsync(cancellationToken);
            }
        }
    }
}
