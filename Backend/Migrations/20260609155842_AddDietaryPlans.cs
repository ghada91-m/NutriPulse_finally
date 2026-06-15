using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

#pragma warning disable CA1814 // Prefer jagged arrays over multidimensional

namespace NutriPulse.Migrations
{
    /// <inheritdoc />
    public partial class AddDietaryPlans : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "DietaryPlans",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    Name = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: false),
                    Description = table.Column<string>(type: "nvarchar(1000)", maxLength: 1000, nullable: false),
                    Goal = table.Column<int>(type: "int", nullable: false),
                    CaloriesMin = table.Column<int>(type: "int", nullable: false),
                    CaloriesMax = table.Column<int>(type: "int", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_DietaryPlans", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "PlanMeals",
                columns: table => new
                {
                    Id = table.Column<int>(type: "int", nullable: false)
                        .Annotation("SqlServer:Identity", "1, 1"),
                    DietaryPlanId = table.Column<int>(type: "int", nullable: false),
                    DayOfWeek = table.Column<int>(type: "int", nullable: false),
                    MealType = table.Column<int>(type: "int", nullable: false),
                    Name = table.Column<string>(type: "nvarchar(200)", maxLength: 200, nullable: false),
                    Description = table.Column<string>(type: "nvarchar(500)", maxLength: 500, nullable: false),
                    EstimatedCalories = table.Column<int>(type: "int", nullable: false),
                    EstimatedProteinG = table.Column<decimal>(type: "decimal(6,1)", precision: 6, scale: 1, nullable: false),
                    EstimatedCarbsG = table.Column<decimal>(type: "decimal(6,1)", precision: 6, scale: 1, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_PlanMeals", x => x.Id);
                    table.ForeignKey(
                        name: "FK_PlanMeals_DietaryPlans_DietaryPlanId",
                        column: x => x.DietaryPlanId,
                        principalTable: "DietaryPlans",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateTable(
                name: "UserDietaryPlans",
                columns: table => new
                {
                    UserId = table.Column<string>(type: "nvarchar(450)", nullable: false),
                    DietaryPlanId = table.Column<int>(type: "int", nullable: false),
                    AssignedAt = table.Column<DateTime>(type: "datetime2", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_UserDietaryPlans", x => x.UserId);
                    table.ForeignKey(
                        name: "FK_UserDietaryPlans_AspNetUsers_UserId",
                        column: x => x.UserId,
                        principalTable: "AspNetUsers",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_UserDietaryPlans_DietaryPlans_DietaryPlanId",
                        column: x => x.DietaryPlanId,
                        principalTable: "DietaryPlans",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.InsertData(
                table: "DietaryPlans",
                columns: new[] { "Id", "CaloriesMax", "CaloriesMin", "Description", "Goal", "Name" },
                values: new object[,]
                {
                    { 1, 1599, 1000, "A structured low-calorie plan designed for steady weight loss through clean, nutrient-dense meals that keep you satisfied.", 0, "Low-Calorie Weight Loss" },
                    { 2, 1999, 1600, "A moderate calorie deficit plan balancing hunger control with sufficient energy for daily activities while promoting consistent weight loss.", 0, "Moderate Deficit Plan" },
                    { 3, 2499, 2000, "A higher-calorie weight loss plan for active individuals who need more fuel while still maintaining a caloric deficit for fat loss.", 0, "Active Weight Loss Plan" },
                    { 4, 2099, 1500, "A well-rounded maintenance plan providing balanced nutrition to sustain current weight with a variety of wholesome foods.", 1, "Balanced Maintenance Plan" },
                    { 5, 2599, 2100, "A maintenance plan for moderately active individuals, providing ample energy through nutrient-rich meals to support an active lifestyle.", 1, "Active Maintenance Plan" },
                    { 6, 3199, 2600, "A high-calorie maintenance plan for highly active or athletic individuals, with generous portions to fuel performance and recovery.", 1, "Athletic Maintenance Plan" },
                    { 7, 2799, 2200, "A clean surplus plan designed to build lean muscle mass with high-protein, calorie-dense meals while minimising fat gain.", 2, "Lean Bulk Plan" },
                    { 8, 3399, 2800, "An aggressive mass-building plan with substantial protein and carbohydrate intake to support serious muscle growth and strength gains.", 2, "Muscle Building Plan" },
                    { 9, 9999, 3400, "A maximum-calorie plan for hard gainers and high-performance athletes, featuring large, energy-dense meals to drive significant weight and muscle gain.", 2, "High-Calorie Gain Plan" }
                });

            migrationBuilder.InsertData(
                table: "PlanMeals",
                columns: new[] { "Id", "DayOfWeek", "Description", "DietaryPlanId", "EstimatedCalories", "EstimatedCarbsG", "EstimatedProteinG", "MealType", "Name" },
                values: new object[,]
                {
                    { 1, 1, "½ cup rolled oats cooked with water, topped with mixed berries and a teaspoon of honey", 1, 280, 45m, 8m, 0, "Oatmeal with Berries" },
                    { 2, 1, "Grilled chicken breast over mixed greens, cucumber, tomato, and lemon-olive oil dressing", 1, 350, 20m, 35m, 1, "Grilled Chicken Salad" },
                    { 3, 1, "Baked salmon fillet with roasted broccoli, zucchini, and a side of brown rice", 1, 400, 22m, 38m, 2, "Baked Salmon with Vegetables" },
                    { 4, 1, "Low-fat plain Greek yogurt with a sprinkle of cinnamon", 1, 120, 10m, 12m, 3, "Greek Yogurt" },
                    { 5, 2, "3 egg whites scrambled with spinach and cherry tomatoes on whole-grain toast", 1, 200, 18m, 20m, 0, "Scrambled Egg Whites" },
                    { 6, 2, "Lean ground turkey seasoned with cumin in large romaine lettuce leaves with fresh salsa", 1, 290, 14m, 28m, 1, "Turkey Lettuce Wraps" },
                    { 7, 2, "Steamed cod fillet with lemon-garlic asparagus and a small portion of quinoa", 1, 370, 18m, 36m, 2, "Steamed Cod with Asparagus" },
                    { 8, 2, "One medium apple sliced and served plain", 1, 80, 21m, 0m, 3, "Apple Slices" },
                    { 9, 3, "Low-fat cottage cheese topped with sliced peaches and a drizzle of honey", 1, 200, 18m, 22m, 0, "Cottage Cheese Bowl" },
                    { 10, 3, "Hearty red lentil soup with carrots, celery, and cumin", 1, 310, 40m, 18m, 1, "Lentil Soup" },
                    { 11, 3, "Herb-baked chicken breast with steamed green beans and a small sweet potato", 1, 380, 20m, 40m, 2, "Herb-Baked Chicken Breast" },
                    { 12, 3, "Baby carrots with 2 tablespoons of hummus", 1, 110, 15m, 5m, 3, "Carrot and Hummus" },
                    { 13, 4, "Blend of banana, low-fat milk, plain protein powder, and ice", 1, 260, 38m, 15m, 0, "Banana Protein Smoothie" },
                    { 14, 4, "Canned tuna mixed with light mayo and celery in a whole-wheat wrap", 1, 290, 22m, 30m, 1, "Tuna Salad Wrap" },
                    { 15, 4, "Shrimp stir-fried with bell peppers and snap peas in a light soy-ginger sauce over brown rice", 1, 360, 28m, 30m, 2, "Shrimp Stir-Fry" },
                    { 16, 4, "Two plain rice cakes topped with a scoop of low-fat cottage cheese", 1, 120, 16m, 10m, 3, "Rice Cake with Cottage Cheese" },
                    { 17, 5, "2-egg omelet filled with diced bell peppers, mushrooms, and onions", 1, 220, 12m, 16m, 0, "Veggie Egg Omelet" },
                    { 18, 5, "Clear broth chicken soup with zucchini, carrots, and celery", 1, 290, 22m, 26m, 1, "Chicken Vegetable Soup" },
                    { 19, 5, "Lean turkey meatballs in marinara sauce over spiralized zucchini noodles", 1, 380, 18m, 34m, 2, "Turkey Meatballs" },
                    { 20, 5, "A cup of mixed strawberries, blueberries, and raspberries", 1, 90, 20m, 2m, 3, "Mixed Berries" },
                    { 21, 6, "Two slices of whole-grain toast with ¼ avocado and a pinch of red pepper flakes", 1, 250, 32m, 7m, 0, "Avocado Toast" },
                    { 22, 6, "Grilled zucchini, bell peppers, and mushrooms in a whole-wheat tortilla with hummus", 1, 310, 42m, 12m, 1, "Grilled Vegetable Wrap" },
                    { 23, 6, "Baked tilapia fillet with steamed broccoli and a squeeze of lemon", 1, 360, 16m, 38m, 2, "Baked Tilapia with Broccoli" },
                    { 24, 6, "3 celery stalks with 1 tablespoon of natural peanut butter", 1, 130, 10m, 5m, 3, "Celery with Peanut Butter" },
                    { 25, 0, "Oat-based protein pancakes topped with fresh blueberries and a light drizzle of maple syrup", 1, 270, 35m, 18m, 0, "Protein Pancakes" },
                    { 26, 0, "Black beans with roasted sweet potato, corn, and a lime-cilantro dressing", 1, 320, 45m, 16m, 1, "Black Bean Bowl" },
                    { 27, 0, "Skinless chicken thigh roasted with herbs, served with steamed broccoli and brown rice", 1, 390, 20m, 35m, 2, "Herb-Roasted Chicken" },
                    { 28, 0, "2 cups of air-popped popcorn lightly seasoned with salt", 1, 100, 20m, 3m, 3, "Plain Popcorn" },
                    { 29, 1, "Two poached eggs on whole-grain toast with smashed avocado and cherry tomatoes", 2, 420, 38m, 18m, 0, "Avocado Toast with Poached Eggs" },
                    { 30, 1, "Grilled chicken over quinoa with roasted vegetables and a tahini drizzle", 2, 480, 45m, 38m, 1, "Quinoa Chicken Bowl" },
                    { 31, 1, "Pan-seared salmon fillet with roasted sweet potato and sautéed spinach", 2, 520, 40m, 40m, 2, "Salmon with Sweet Potato" },
                    { 32, 1, "One medium apple with 30g of low-fat cheddar cheese", 2, 180, 28m, 8m, 3, "Apple with Cheese" },
                    { 33, 2, "Greek yogurt layered with granola, honey, and fresh mixed berries", 2, 400, 50m, 20m, 0, "Greek Yogurt Parfait" },
                    { 34, 2, "Sliced turkey with avocado, lettuce, and mustard on whole-grain bread", 2, 450, 40m, 30m, 1, "Turkey Avocado Sandwich" },
                    { 35, 2, "Chicken breast with broccoli, peppers, and snap peas in teriyaki sauce over brown rice", 2, 520, 45m, 38m, 2, "Chicken Vegetable Stir-Fry" },
                    { 36, 2, "A small handful of almonds, walnuts, and dried cranberries", 2, 200, 22m, 6m, 3, "Trail Mix" },
                    { 37, 3, "Whole-grain waffles with fresh strawberries and a light drizzle of maple syrup", 2, 390, 55m, 14m, 0, "Whole-Grain Waffles with Berries" },
                    { 38, 3, "Grilled chicken, hummus, feta, cucumber, and olives in a whole-wheat tortilla", 2, 460, 40m, 28m, 1, "Mediterranean Wrap" },
                    { 39, 3, "Lean ground beef with bell peppers and onions over brown rice with salsa", 2, 530, 42m, 38m, 2, "Beef and Vegetable Bowl" },
                    { 40, 3, "Low-fat cottage cheese topped with fresh pineapple chunks", 2, 190, 22m, 14m, 3, "Cottage Cheese with Pineapple" },
                    { 41, 4, "Oat bran cooked with low-fat milk, topped with banana and a teaspoon of brown sugar", 2, 380, 55m, 14m, 0, "Oat Bran Porridge" },
                    { 42, 4, "Hearty lentil soup with wilted spinach, tomato, and warm spices", 2, 440, 50m, 22m, 1, "Lentil and Spinach Soup" },
                    { 43, 4, "Herb-baked cod with roasted zucchini, tomatoes, and a side of quinoa", 2, 500, 35m, 38m, 2, "Baked Cod with Roasted Vegetables" },
                    { 44, 4, "One small banana with 1 tablespoon of almond butter", 2, 200, 30m, 5m, 3, "Banana with Almond Butter" },
                    { 45, 5, "3-egg omelet with spinach, feta cheese, and sun-dried tomatoes", 2, 360, 18m, 22m, 0, "Spinach and Feta Omelet" },
                    { 46, 5, "Grilled chicken over romaine with a light Caesar dressing and whole-grain croutons", 2, 450, 25m, 36m, 1, "Chicken Caesar Salad" },
                    { 47, 5, "Lean pork tenderloin with roasted Brussels sprouts and mashed sweet potato", 2, 520, 38m, 40m, 2, "Pork Tenderloin with Vegetables" },
                    { 48, 5, "Two sticks of low-fat string cheese with a small pear", 2, 170, 18m, 12m, 3, "String Cheese and Pear" },
                    { 49, 6, "Blended frozen banana and berries topped with granola, chia seeds, and kiwi", 2, 400, 58m, 18m, 0, "Smoothie Bowl" },
                    { 50, 6, "Sautéed shrimp in corn tortillas with cabbage slaw, avocado, and lime", 2, 460, 45m, 28m, 1, "Shrimp Tacos" },
                    { 51, 6, "Ground turkey chili with kidney beans, tomatoes, corn, and warm spices", 2, 530, 48m, 38m, 2, "Turkey Chili" },
                    { 52, 6, "1 cup steamed edamame lightly salted", 2, 190, 12m, 16m, 3, "Edamame" },
                    { 53, 0, "Egg-dipped whole-grain bread browned and topped with fresh berries", 2, 410, 52m, 16m, 0, "Whole-Grain French Toast" },
                    { 54, 0, "Ahi tuna with sushi rice, cucumber, edamame, and ponzu dressing", 2, 470, 50m, 32m, 1, "Tuna Poke Bowl" },
                    { 55, 0, "Oven-roasted chicken breast with herbed potatoes and steamed green beans", 2, 510, 40m, 38m, 2, "Roast Chicken with Potatoes" },
                    { 56, 0, "3 tablespoons hummus with cucumber, carrot, and celery sticks", 2, 200, 25m, 7m, 3, "Hummus and Veggie Sticks" },
                    { 57, 1, "Scrambled eggs with black beans, peppers, and salsa in a whole-wheat tortilla", 3, 500, 52m, 24m, 0, "Breakfast Burrito" },
                    { 58, 1, "Grilled chicken thigh over brown rice with roasted corn and black beans", 3, 580, 58m, 42m, 1, "Grilled Chicken Rice Bowl" },
                    { 59, 1, "Pan-seared salmon over whole-wheat pasta with garlic, cherry tomatoes, and spinach", 3, 640, 65m, 40m, 2, "Salmon Pasta" },
                    { 60, 1, "A small handful of mixed nuts with a cup of fresh fruit", 3, 240, 28m, 7m, 3, "Mixed Nuts and Fruit" },
                    { 61, 2, "1 cup oatmeal cooked with milk, topped with walnuts and banana slices", 3, 480, 62m, 14m, 0, "Oatmeal with Nuts and Banana" },
                    { 62, 2, "Lean flank steak over spinach with roasted beets, feta, and balsamic glaze", 3, 570, 30m, 44m, 1, "Grilled Steak Salad" },
                    { 63, 2, "Tender chicken in a spiced tomato-cream sauce with basmati rice", 3, 650, 60m, 42m, 2, "Chicken Tikka Masala" },
                    { 64, 2, "A quality protein bar with at least 10g protein and minimal added sugar", 3, 230, 28m, 15m, 3, "Protein Bar" },
                    { 65, 3, "Whole-grain bagel with light cream cheese, smoked salmon, and capers", 3, 510, 58m, 25m, 0, "Smoked Salmon Bagel" },
                    { 66, 3, "Quinoa with roasted butternut squash, chickpeas, and tahini dressing", 3, 560, 72m, 20m, 1, "Quinoa and Roasted Vegetable Bowl" },
                    { 67, 3, "Grilled BBQ chicken thigh with corn on the cob and coleslaw", 3, 640, 58m, 44m, 2, "BBQ Chicken with Corn" },
                    { 68, 3, "Half an avocado on whole-grain crackers with a pinch of sea salt", 3, 250, 28m, 5m, 3, "Avocado and Crackers" },
                    { 69, 4, "3 eggs scrambled with mushrooms, spinach, onion, and feta on sourdough toast", 3, 470, 45m, 22m, 0, "Veggie Scramble on Toast" },
                    { 70, 4, "White bean and chicken soup with kale, tomatoes, and whole-grain bread", 3, 580, 55m, 40m, 1, "White Bean and Chicken Soup" },
                    { 71, 4, "Lean turkey Bolognese sauce over whole-wheat spaghetti with Parmesan", 3, 650, 68m, 40m, 2, "Turkey Bolognese" },
                    { 72, 4, "Whey protein powder blended with low-fat milk and a tablespoon of cocoa", 3, 240, 25m, 20m, 3, "Chocolate Protein Shake" },
                    { 73, 5, "3 fried eggs on whole-grain toast with sliced tomato and a glass of orange juice", 3, 490, 50m, 24m, 0, "Eggs and Toast" },
                    { 74, 5, "Farro with roasted eggplant, cucumber, olives, feta, and lemon-herb dressing", 3, 570, 68m, 22m, 1, "Mediterranean Grain Bowl" },
                    { 75, 5, "Teriyaki-glazed salmon over steamed rice with broccoli and edamame", 3, 660, 62m, 42m, 2, "Teriyaki Salmon Bowl" },
                    { 76, 5, "Whole-grain toast with natural peanut butter and banana slices", 3, 240, 30m, 8m, 3, "Peanut Butter Banana Toast" },
                    { 77, 6, "Whole-wheat pancakes topped with fresh mixed berries and maple syrup", 3, 500, 72m, 16m, 0, "Whole-Wheat Pancakes" },
                    { 78, 6, "Grilled chicken in a whole-wheat pita with tzatziki, tomato, and cucumber", 3, 560, 48m, 38m, 1, "Grilled Chicken Pita" },
                    { 79, 6, "Lean beef strips stir-fried with vegetables in oyster sauce over brown rice", 3, 650, 58m, 42m, 2, "Beef Stir-Fry" },
                    { 80, 6, "Banana, spinach, almond milk, and a tablespoon of honey blended", 3, 230, 35m, 12m, 3, "Green Smoothie" },
                    { 81, 0, "Fried egg, turkey sausage, and cheddar on a whole-grain English muffin", 3, 500, 52m, 24m, 0, "Breakfast Sandwich" },
                    { 82, 0, "Slow-cooked chicken and red lentil curry with basmati rice", 3, 570, 55m, 40m, 1, "Chicken and Lentil Curry" },
                    { 83, 0, "Grilled lean pork chop with roasted carrots, sweet potato, and green beans", 3, 640, 50m, 44m, 2, "Pork Chop with Vegetables" },
                    { 84, 0, "Whole-grain crackers with fresh guacamole and a squeeze of lime", 3, 250, 30m, 4m, 3, "Crackers with Guacamole" },
                    { 85, 1, "1½ cups whole-grain cereal with low-fat milk and sliced banana", 4, 380, 62m, 12m, 0, "Whole-Grain Cereal with Milk" },
                    { 86, 1, "Sliced chicken breast with avocado, lettuce, and tomato in a whole-wheat wrap", 4, 460, 38m, 34m, 1, "Chicken and Vegetable Wrap" },
                    { 87, 1, "Whole-wheat pasta with sautéed seasonal vegetables, garlic, and olive oil", 4, 530, 72m, 20m, 2, "Pasta Primavera" },
                    { 88, 1, "Two low-fat string cheese sticks with one medium apple", 4, 180, 24m, 10m, 3, "String Cheese and Apple" },
                    { 89, 2, "Rolled oats soaked in almond milk with chia seeds, topped with fresh berries", 4, 390, 58m, 14m, 0, "Overnight Oats" },
                    { 90, 2, "Tuna melt on whole-grain bread with melted cheddar and tomato", 4, 450, 36m, 34m, 1, "Open-Faced Tuna Melt" },
                    { 91, 2, "Hearty chicken stew with potatoes, carrots, and fresh herbs", 4, 540, 45m, 38m, 2, "Chicken Stew" },
                    { 92, 2, "A small 30g handful of mixed unsalted nuts", 4, 190, 10m, 5m, 3, "Mixed Nuts" },
                    { 93, 3, "Blend of frozen mango, banana, low-fat milk, and vanilla protein powder", 4, 400, 52m, 22m, 0, "Fruit Protein Smoothie" },
                    { 94, 3, "Smoked salmon with romaine, light Caesar dressing, and Parmesan in a whole-wheat wrap", 4, 470, 35m, 32m, 1, "Salmon Caesar Wrap" },
                    { 95, 3, "Lean beef in corn tortillas with lettuce, tomato, cheese, and salsa", 4, 540, 48m, 35m, 2, "Beef Tacos" },
                    { 96, 3, "One medium banana with 1 tablespoon of peanut butter", 4, 190, 28m, 6m, 3, "Banana with Peanut Butter" },
                    { 97, 4, "Baked egg muffins with diced bell pepper, spinach, and feta cheese", 4, 380, 20m, 24m, 0, "Baked Egg Muffins" },
                    { 98, 4, "Pinto beans over brown rice with roasted peppers, corn, and Greek yogurt", 4, 450, 62m, 20m, 1, "Bean Burrito Bowl" },
                    { 99, 4, "Baked chicken breast with marinara sauce, mozzarella, and whole-wheat spaghetti", 4, 530, 42m, 40m, 2, "Chicken Parmesan" },
                    { 100, 4, "Low-fat vanilla yogurt with a sprinkle of granola", 4, 180, 24m, 12m, 3, "Low-Fat Yogurt" },
                    { 101, 5, "Half a whole-grain bagel with light cream cheese and sliced cucumber", 4, 400, 58m, 16m, 0, "Bagel with Cream Cheese" },
                    { 102, 5, "Chopped romaine with grilled chicken, olives, feta, and Greek dressing", 4, 450, 22m, 36m, 1, "Greek Salad with Chicken" },
                    { 103, 5, "Garlic butter shrimp over steamed white rice with sautéed vegetables", 4, 530, 55m, 34m, 2, "Garlic Shrimp and Rice" },
                    { 104, 5, "1.5 cups of air-popped popcorn with a small orange", 4, 180, 35m, 4m, 3, "Popcorn and Orange" },
                    { 105, 6, "Baked egg frittata with zucchini, tomatoes, and mozzarella", 4, 390, 22m, 22m, 0, "Vegetable Frittata" },
                    { 106, 6, "Turkey, bacon, lettuce, tomato, and avocado on whole-grain bread", 4, 470, 42m, 32m, 1, "Turkey Club Sandwich" },
                    { 107, 6, "Roasted chicken thighs with herb-seasoned potatoes and green beans", 4, 540, 45m, 38m, 2, "One-Pan Chicken and Potatoes" },
                    { 108, 6, "3 tablespoons hummus with half a small whole-wheat pita", 4, 190, 28m, 8m, 3, "Hummus and Pita" },
                    { 109, 0, "Egg-dipped whole-grain bread browned with cinnamon and fresh fruit", 4, 400, 55m, 16m, 0, "Cinnamon French Toast" },
                    { 110, 0, "Hearty black bean soup with a dollop of Greek yogurt and a whole-grain roll", 4, 460, 58m, 22m, 1, "Black Bean Soup" },
                    { 111, 0, "Herb-baked salmon fillet served with lemon quinoa and steamed asparagus", 4, 540, 42m, 40m, 2, "Baked Salmon with Quinoa" },
                    { 112, 0, "Oat-based energy balls rolled in coconut flakes and sweetened with dates", 4, 190, 25m, 6m, 3, "Energy Balls" },
                    { 113, 1, "Steel-cut oats cooked with whole milk, topped with walnuts, banana, and honey", 5, 510, 65m, 22m, 0, "High-Protein Oatmeal" },
                    { 114, 1, "BBQ grilled chicken breast on a brioche bun with coleslaw and pickles", 5, 620, 58m, 40m, 1, "BBQ Chicken Sandwich" },
                    { 115, 1, "Stir-fried lean beef with broccoli in a savory brown sauce over steamed rice", 5, 680, 60m, 44m, 2, "Beef and Broccoli" },
                    { 116, 1, "Protein shake blended with banana and a cup of berries", 5, 240, 28m, 20m, 3, "Protein Shake with Fruit" },
                    { 117, 2, "3-egg scramble with turkey sausage, bell peppers, and whole-grain toast", 5, 500, 38m, 28m, 0, "Egg Scramble Plate" },
                    { 118, 2, "Whole-wheat penne with grilled chicken, sun-dried tomatoes, and arugula pesto", 5, 630, 68m, 40m, 1, "Chicken Arugula Pasta" },
                    { 119, 2, "Herb-marinated pork loin with roasted potatoes, parsnips, and green beans", 5, 670, 50m, 46m, 2, "Baked Pork Loin" },
                    { 120, 2, "1 cup low-fat cottage cheese with fresh pineapple and a drizzle of honey", 5, 240, 30m, 16m, 3, "Cottage Cheese with Fruit" },
                    { 121, 3, "Whole-wheat tortilla with scrambled eggs, cheese, beans, and hot sauce", 5, 520, 55m, 26m, 0, "Hearty Breakfast Burrito" },
                    { 122, 3, "Tuna salad with melted Swiss cheese pressed in whole-grain sourdough", 5, 610, 50m, 38m, 1, "Tuna Melt Panini" },
                    { 123, 3, "Chicken fried rice with vegetables, soy sauce, and sesame oil", 5, 680, 72m, 38m, 2, "Chicken Fried Rice" },
                    { 124, 3, "Full-fat Greek yogurt with 2 tablespoons granola and berries", 5, 240, 32m, 14m, 3, "Greek Yogurt with Granola" },
                    { 125, 4, "Oatmeal made with milk, stirred with protein powder, and topped with banana", 5, 510, 62m, 24m, 0, "Banana Protein Oatmeal" },
                    { 126, 4, "Hearty chicken and rice soup with vegetables and a whole-grain roll", 5, 620, 62m, 40m, 1, "Chicken and Rice Soup" },
                    { 127, 4, "Bell peppers stuffed with lean ground beef, brown rice, and tomato sauce", 5, 670, 58m, 42m, 2, "Stuffed Bell Peppers" },
                    { 128, 4, "One large apple with 2 tablespoons almond butter", 5, 240, 34m, 6m, 3, "Apple with Almond Butter" },
                    { 129, 5, "Whole-grain waffles with two fried eggs and fresh orange juice", 5, 510, 60m, 22m, 0, "Waffles with Fried Eggs" },
                    { 130, 5, "Shrimp with colorful vegetables and hoisin sauce over jasmine rice", 5, 620, 65m, 36m, 1, "Shrimp Stir-Fry Bowl" },
                    { 131, 5, "Pan-seared salmon with garlic mashed potatoes and sautéed spinach", 5, 680, 52m, 42m, 2, "Salmon and Mashed Potatoes" },
                    { 132, 5, "2 cups air-popped popcorn with two string cheese sticks", 5, 240, 30m, 10m, 3, "Popcorn and String Cheese" },
                    { 133, 6, "Lean sirloin steak with two fried eggs and whole-grain toast", 5, 520, 22m, 36m, 0, "Steak and Eggs" },
                    { 134, 6, "Turkey, ham, cheese, lettuce, tomato, and avocado on toasted whole-grain bread", 5, 630, 52m, 38m, 1, "Club Sandwich" },
                    { 135, 6, "Tender lamb chunks with root vegetables in a hearty broth over couscous", 5, 680, 55m, 44m, 2, "Lamb and Vegetable Stew" },
                    { 136, 6, "Two homemade oat-based cookies with raisins and walnuts", 5, 240, 38m, 6m, 3, "Oat Cookies" },
                    { 137, 0, "Full-fat Greek yogurt with mixed nuts, seeds, honey, and fresh berries", 5, 510, 52m, 22m, 0, "Yogurt and Nut Bowl" },
                    { 138, 0, "Ahi tuna poke over sushi rice with cucumber, avocado, and sesame dressing", 5, 620, 62m, 38m, 1, "Ahi Tuna Poke Bowl" },
                    { 139, 0, "Roasted chicken with herbed roast potatoes, carrots, and steamed broccoli", 5, 680, 50m, 48m, 2, "Sunday Roast Chicken" },
                    { 140, 0, "30g of cheddar with whole-grain crackers and a small bunch of grapes", 5, 240, 24m, 10m, 3, "Cheese and Crackers" },
                    { 141, 1, "Oatmeal with whole milk, whey protein, banana, peanut butter, and honey", 6, 640, 72m, 30m, 0, "Power Breakfast Bowl" },
                    { 142, 1, "Grilled chicken breast with white rice, black beans, and a side salad", 6, 780, 80m, 50m, 1, "Chicken Rice and Beans" },
                    { 143, 1, "Whole-wheat spaghetti with hearty ground beef bolognese and Parmesan", 6, 830, 95m, 48m, 2, "Pasta with Meat Sauce" },
                    { 144, 1, "A glass of whole milk with two homemade protein cookies", 6, 340, 42m, 18m, 3, "Milk and Protein Cookies" },
                    { 145, 2, "3 scrambled eggs, lean turkey sausage, grilled tomatoes, and whole-grain toast", 6, 650, 50m, 38m, 0, "Full Cooked Breakfast" },
                    { 146, 2, "Two grilled chicken breasts in large whole-wheat tortillas with avocado and salsa", 6, 770, 62m, 55m, 1, "Double Chicken Wrap" },
                    { 147, 2, "6oz lean sirloin steak with a loaded baked potato and steamed broccoli", 6, 840, 72m, 55m, 2, "Steak with Baked Potato" },
                    { 148, 2, "Whey protein blended with whole milk, banana, oats, and peanut butter", 6, 350, 35m, 30m, 3, "Protein Smoothie" },
                    { 149, 3, "Whole-grain bagel with egg, cheddar, turkey sausage, and fresh fruit", 6, 640, 65m, 32m, 0, "Egg and Cheese Bagel Platter" },
                    { 150, 3, "Farro bowl with grilled sirloin, roasted vegetables, and chimichurri", 6, 780, 75m, 50m, 1, "Grain Bowl with Steak" },
                    { 151, 3, "Creamy chicken tikka masala with basmati rice and warm naan bread", 6, 830, 88m, 48m, 2, "Chicken Curry with Naan" },
                    { 152, 3, "Blended banana, peanut butter, whole milk, and honey", 6, 340, 42m, 20m, 3, "Peanut Butter Banana Shake" },
                    { 153, 4, "Whole-wheat pancakes with scrambled eggs, maple syrup, and mixed berries", 6, 650, 88m, 28m, 0, "Thick Pancake Stack" },
                    { 154, 4, "Garlic butter shrimp over linguine with cherry tomatoes and a side salad", 6, 770, 82m, 44m, 1, "Shrimp Pasta" },
                    { 155, 4, "Slow-cooked pork ribs with coleslaw, corn bread, and baked beans", 6, 840, 65m, 52m, 2, "Pork Ribs with Sides" },
                    { 156, 4, "Greek yogurt with mixed nuts, granola, and a drizzle of honey", 6, 350, 38m, 22m, 3, "Yogurt and Nut Crunch" },
                    { 157, 5, "2 poached eggs with smoked salmon, avocado, and whole-grain toast", 6, 640, 52m, 38m, 0, "Smoked Salmon and Egg Plate" },
                    { 158, 5, "Large burrito bowl with chicken, rice, beans, cheese, guacamole, and sour cream", 6, 780, 82m, 46m, 1, "Burrito Bowl" },
                    { 159, 5, "Teriyaki salmon over steamed rice with edamame and miso soup", 6, 840, 82m, 50m, 2, "Salmon Teriyaki Bowl" },
                    { 160, 5, "Assorted cheese, deli turkey, whole-grain crackers, and dried fruit", 6, 340, 25m, 20m, 3, "Cheese and Deli Platter" },
                    { 161, 6, "4 eggs scrambled with vegetables, served with golden hash browns and toast", 6, 660, 62m, 28m, 0, "Egg Scramble with Hash Browns" },
                    { 162, 6, "Two quarter-pound lean beef burger patties on whole-grain buns with all the toppings", 6, 790, 65m, 50m, 1, "Lean Beef Burgers" },
                    { 163, 6, "Oven-roasted beef with garlic mashed potatoes and roasted vegetables", 6, 840, 62m, 58m, 2, "Roast Beef with Potatoes" },
                    { 164, 6, "Two oat-based energy bars with a large glass of whole milk", 6, 340, 48m, 16m, 3, "Oat Bars and Milk" },
                    { 165, 0, "Belgian waffles with turkey bacon, fried eggs, and maple syrup", 6, 650, 70m, 28m, 0, "Waffles and Turkey Bacon" },
                    { 166, 0, "Mixed seafood linguine in a tomato cream sauce with garlic bread", 6, 780, 85m, 48m, 1, "Seafood Pasta" },
                    { 167, 0, "Roast chicken with stuffing, roasted root vegetables, and gravy", 6, 830, 68m, 56m, 2, "Full Sunday Roast" },
                    { 168, 0, "Hard-boiled eggs, turkey slices, and a cup of mixed fruit", 6, 350, 35m, 24m, 3, "Protein and Fruit Platter" },
                    { 169, 1, "2 cups oatmeal made with whole milk, whey protein, banana, and peanut butter", 7, 560, 70m, 28m, 0, "Protein Oatmeal Stack" },
                    { 170, 1, "Grilled chicken thigh over quinoa with roasted sweet potatoes and tahini drizzle", 7, 670, 62m, 48m, 1, "Chicken and Quinoa Bowl" },
                    { 171, 1, "Lean beef with colorful vegetables in oyster sauce over brown rice", 7, 720, 72m, 46m, 2, "Beef Stir-Fry over Brown Rice" },
                    { 172, 1, "A handful of nuts and dried fruit with two slices of Swiss cheese", 7, 270, 28m, 12m, 3, "Trail Mix and Cheese" },
                    { 173, 2, "4-egg omelet with cheddar, ham, and peppers with whole-grain toast", 7, 550, 42m, 32m, 0, "Ham and Cheese Omelet" },
                    { 174, 2, "Baked salmon over farro with roasted asparagus, cherry tomatoes, and lemon", 7, 680, 65m, 44m, 1, "Salmon Grain Bowl" },
                    { 175, 2, "Whole-wheat pasta with ground turkey, mozzarella, and marinara, baked until bubbly", 7, 720, 75m, 44m, 2, "Turkey Pasta Bake" },
                    { 176, 2, "Banana blended with whey protein, low-fat milk, and a teaspoon of honey", 7, 270, 32m, 20m, 3, "Banana Protein Shake" },
                    { 177, 3, "Thick whole-grain French toast with maple syrup, scrambled eggs, and berries", 7, 560, 78m, 20m, 0, "French Toast with Fruit" },
                    { 178, 3, "Lean sirloin over roasted potatoes with garlic butter green beans", 7, 670, 58m, 48m, 1, "Steak and Potato Bowl" },
                    { 179, 3, "Grilled chicken with peppers and onions in whole-wheat tortillas with guacamole", 7, 720, 70m, 44m, 2, "Chicken Fajitas" },
                    { 180, 3, "Low-fat cottage cheese with granola and sliced strawberries", 7, 270, 28m, 18m, 3, "Cottage Cheese and Granola" },
                    { 181, 4, "2 slices whole-grain toast with smashed avocado and 3 poached eggs", 7, 560, 48m, 24m, 0, "Avocado and Poached Eggs" },
                    { 182, 4, "Soba noodles with grilled chicken, edamame, and sesame-ginger dressing", 7, 670, 62m, 46m, 1, "Sesame Chicken Noodle Bowl" },
                    { 183, 4, "Herb-crusted pork tenderloin with roasted sweet potato and steamed broccoli", 7, 720, 60m, 48m, 2, "Herb-Crusted Pork Tenderloin" },
                    { 184, 4, "A protein bar with a glass of low-fat milk", 7, 270, 28m, 18m, 3, "Protein Bar and Milk" },
                    { 185, 5, "Scrambled eggs, black beans, cheese, and salsa in a large whole-wheat tortilla", 7, 560, 55m, 28m, 0, "Egg Burrito" },
                    { 186, 5, "Whole-wheat pasta with tuna, olives, cherry tomatoes, and light mayo dressing", 7, 670, 70m, 40m, 1, "Tuna Pasta Salad" },
                    { 187, 5, "Creamy grits topped with garlic butter shrimp and a side of sautéed greens", 7, 720, 72m, 38m, 2, "Shrimp and Grits" },
                    { 188, 5, "Full-fat Greek yogurt with walnuts, almonds, and a drizzle of honey", 7, 270, 22m, 18m, 3, "Greek Yogurt and Nuts" },
                    { 189, 6, "Whole-grain pancakes with scrambled eggs and fresh fruit", 7, 560, 65m, 24m, 0, "Pancakes with Scrambled Eggs" },
                    { 190, 6, "Chicken burrito bowl with rice, beans, corn, cheese, and salsa", 7, 680, 68m, 44m, 1, "Chicken Burrito Bowl" },
                    { 191, 6, "Grilled lamb chops with roasted root vegetables and mint yogurt sauce", 7, 720, 50m, 48m, 2, "Grilled Lamb Chops" },
                    { 192, 6, "Whole-grain toast with peanut butter, banana slices, and a drizzle of honey", 7, 270, 38m, 8m, 3, "Peanut Butter Banana Toast" },
                    { 193, 0, "Scrambled eggs with smoked salmon, cream cheese, and chives on toast", 7, 560, 42m, 30m, 0, "Smoked Salmon Scramble" },
                    { 194, 0, "Asian-style noodle soup with chicken, bok choy, and soft-boiled eggs", 7, 670, 65m, 44m, 1, "Asian Noodle Soup" },
                    { 195, 0, "Sliced roast beef with mashed potatoes, roasted carrots, and beef gravy", 7, 720, 55m, 52m, 2, "Roast Beef Dinner" },
                    { 196, 0, "An assortment of cheese, crackers, and fresh fruit", 7, 270, 28m, 12m, 3, "Cheese and Fruit Board" },
                    { 197, 1, "2.5 cups oatmeal with whole milk, whey protein, nut butter, banana, and berries", 8, 720, 88m, 34m, 0, "Muscle Oatmeal" },
                    { 198, 1, "Two grilled chicken breasts over brown rice with roasted vegetables and tzatziki", 8, 830, 80m, 60m, 1, "Double Chicken Rice" },
                    { 199, 1, "8oz lean sirloin steak with roasted potatoes, grilled asparagus, and garlic butter", 8, 880, 75m, 58m, 2, "Steak and Roasted Potatoes" },
                    { 200, 1, "Whole milk blended with banana, peanut butter, oats, and whey protein", 8, 380, 48m, 28m, 3, "Mass Gainer Shake" },
                    { 201, 2, "6 whole eggs scrambled with turkey sausage, cheese, and vegetables, served with toast", 8, 730, 50m, 42m, 0, "6-Egg Scramble Plate" },
                    { 202, 2, "Whole-wheat pasta with a rich ground beef and tomato sauce, topped with Parmesan", 8, 840, 92m, 50m, 1, "Beef Pasta with Tomato Sauce" },
                    { 203, 2, "Two salmon fillets with steamed rice, edamame, and miso ginger dressing", 8, 880, 82m, 54m, 2, "Salmon and Rice Plate" },
                    { 204, 2, "4 rice cakes with peanut butter and all-fruit jam", 8, 380, 55m, 12m, 3, "PB Rice Cakes" },
                    { 205, 3, "3 eggs, turkey sausage, grilled tomatoes, baked beans, and whole-grain toast", 8, 720, 55m, 40m, 0, "Full English Breakfast" },
                    { 206, 3, "A large whole-wheat burrito filled with chicken, rice, beans, cheese, and guacamole", 8, 840, 85m, 52m, 1, "Chicken Burrito" },
                    { 207, 3, "Baked chicken thighs served over whole-wheat pasta with roasted tomato sauce", 8, 880, 88m, 52m, 2, "Chicken Thighs and Pasta" },
                    { 208, 3, "Full-fat Greek yogurt with 4 tablespoons granola and sliced banana", 8, 380, 50m, 20m, 3, "Granola and Yogurt" },
                    { 209, 4, "Acai blend topped with granola, nuts, banana, coconut flakes, and honey", 8, 720, 92m, 32m, 0, "Acai Smoothie Bowl" },
                    { 210, 4, "Grilled sirloin over farro with roasted vegetables and chimichurri sauce", 8, 840, 78m, 54m, 1, "Steak and Grain Bowl" },
                    { 211, 4, "Slow-roasted pork shoulder with sweet potato mash and steamed broccoli", 8, 880, 72m, 55m, 2, "Roasted Pork Shoulder" },
                    { 212, 4, "Assorted hard cheeses, walnuts, almonds, and whole-grain crackers", 8, 380, 28m, 18m, 3, "Cheese and Nut Board" },
                    { 213, 5, "Protein-fortified pancakes with fried eggs, turkey bacon, and maple syrup", 8, 720, 88m, 32m, 0, "Power Pancake Plate" },
                    { 214, 5, "Grilled lamb leg with steamed basmati rice, tzatziki, and roasted vegetables", 8, 830, 80m, 55m, 1, "Lamb and Rice" },
                    { 215, 5, "Hearty meatball sub with marinara and mozzarella on a whole-grain hoagie roll", 8, 880, 85m, 52m, 2, "Meatball Sub" },
                    { 216, 5, "Two slices whole-grain toast with avocado and two hard-boiled eggs", 8, 380, 38m, 18m, 3, "Avocado Toast and Boiled Eggs" },
                    { 217, 6, "Scrambled eggs with diced potatoes, peppers, onions, and cheese, served with toast", 8, 720, 72m, 38m, 0, "Egg and Potato Scramble" },
                    { 218, 6, "Grilled chicken with whole-wheat pasta tossed in basil pesto and Parmesan", 8, 840, 88m, 50m, 1, "Chicken Pesto Pasta" },
                    { 219, 6, "Slow-cooked BBQ pork ribs with corn on the cob and baked potato", 8, 880, 72m, 52m, 2, "BBQ Ribs and Sides" },
                    { 220, 6, "Two high-protein bars as a convenient calorie boost", 8, 380, 42m, 28m, 3, "Protein Bars" },
                    { 221, 0, "Stack of whole-wheat waffles with eggs, turkey bacon, maple syrup, and fresh fruit", 8, 720, 90m, 28m, 0, "Sunday Waffle Stack" },
                    { 222, 0, "Thick-cut roast beef with horseradish, lettuce, tomato, and cheese on sourdough", 8, 840, 80m, 52m, 1, "Roast Beef Sandwich" },
                    { 223, 0, "Roasted duck with orange glaze, roasted potatoes, and seasonal vegetables", 8, 880, 60m, 58m, 2, "Roasted Duck" },
                    { 224, 0, "Whole milk blended with banana, chocolate protein, and peanut butter", 8, 380, 48m, 18m, 3, "Whole-Milk Shake" },
                    { 225, 1, "Large oatmeal with whole milk, protein powder, nut butter, and granola", 9, 820, 100m, 36m, 0, "Mega Breakfast Bowl" },
                    { 226, 1, "Large portion of grilled chicken with brown rice, black beans, avocado, and cheese", 9, 970, 100m, 62m, 1, "Chicken Rice and Beans Mega" },
                    { 227, 1, "10oz sirloin steak with baked potato, sour cream, steamed vegetables, and garlic bread", 9, 1020, 88m, 62m, 2, "Steak Dinner" },
                    { 228, 1, "Whole milk, oats, banana, peanut butter, honey, and whey protein blended", 9, 450, 55m, 30m, 3, "Super Shake" },
                    { 229, 2, "6 eggs scrambled with cheese and vegetables on 4 slices whole-grain toast", 9, 820, 70m, 44m, 0, "Egg Feast" },
                    { 230, 2, "2 large salmon fillets over whole-wheat linguine with cream sauce and garlic bread", 9, 970, 100m, 55m, 1, "Salmon Pasta" },
                    { 231, 2, "Three baked chicken thighs with herbed mashed potatoes, gravy, and roasted vegetables", 9, 1020, 92m, 58m, 2, "Chicken Thigh Dinner" },
                    { 232, 2, "6 rice cakes layered with peanut and almond butter", 9, 450, 58m, 14m, 3, "Nut Butter Rice Cakes" },
                    { 233, 3, "Stack of protein-enriched pancakes with scrambled eggs, turkey sausage, and berries", 9, 820, 100m, 34m, 0, "Pancake and Egg Feast" },
                    { 234, 3, "Seasoned ground beef over steamed rice with roasted peppers, corn, beans, and sour cream", 9, 970, 100m, 58m, 1, "Large Beef Bowl" },
                    { 235, 3, "Large portion of beef bolognese over whole-wheat spaghetti with Parmesan and garlic bread", 9, 1020, 105m, 54m, 2, "Pasta Bolognese" },
                    { 236, 3, "Whey protein blended with whole milk, oats, banana, and cocoa powder", 9, 450, 52m, 32m, 3, "Chocolate Protein Smoothie" },
                    { 237, 4, "4 eggs, thick-cut bacon, sausages, baked beans, grilled tomatoes, mushrooms, and toast", 9, 820, 72m, 44m, 0, "Full Cooked Breakfast" },
                    { 238, 4, "Large portion of garlic butter shrimp over fettuccine with Parmesan and a side salad", 9, 970, 105m, 50m, 1, "Shrimp and Pasta" },
                    { 239, 4, "Large BBQ chicken with baked potato, coleslaw, and corn on the cob", 9, 1020, 90m, 60m, 2, "BBQ Chicken Dinner" },
                    { 240, 4, "Large full-fat Greek yogurt with granola, mixed nuts, and a drizzle of honey", 9, 450, 62m, 22m, 3, "Granola and Yogurt" },
                    { 241, 5, "Large smoothie with whole milk, banana, oats, and protein powder, plus 4 scrambled eggs", 9, 820, 88m, 38m, 0, "Smoothie and Eggs" },
                    { 242, 5, "Extra-large ahi tuna poke bowl with sushi rice, avocado, cucumber, and sesame dressing", 9, 970, 98m, 52m, 1, "XL Poke Bowl" },
                    { 243, 5, "Slow-cooked beef chuck with roasted sweet potato, carrots, and thick beef gravy", 9, 1020, 92m, 58m, 2, "Beef and Sweet Potato" },
                    { 244, 5, "Overnight oats with peanut butter, banana, and honey", 9, 450, 62m, 16m, 3, "Peanut Butter Banana Oats" },
                    { 245, 6, "4 Belgian waffles with scrambled eggs, turkey bacon, maple syrup, and fresh fruit", 9, 820, 98m, 30m, 0, "Belgian Waffle Plate" },
                    { 246, 6, "Two large whole-wheat burritos with beef, rice, beans, cheese, guacamole, and salsa", 9, 970, 100m, 55m, 1, "Large Burrito Platter" },
                    { 247, 6, "Rack of lamb with roasted potatoes, grilled asparagus, and a mint yogurt sauce", 9, 1020, 85m, 60m, 2, "Rack of Lamb" },
                    { 248, 6, "Whole milk, whey protein, oats, banana, cocoa powder, and almond butter blended", 9, 450, 55m, 30m, 3, "Mass Smoothie" },
                    { 249, 0, "4 poached eggs on 4 slices of whole-grain toast with avocado and smoked salmon", 9, 820, 80m, 36m, 0, "Avocado and Egg Feast" },
                    { 250, 0, "Full roast chicken with stuffing, roasted potatoes, carrots, parsnips, and gravy", 9, 970, 85m, 65m, 1, "Full Roast Chicken Dinner" },
                    { 251, 0, "Slow-cooked beef ribs with baked potato, steamed broccoli, and tangy BBQ sauce", 9, 1020, 88m, 62m, 2, "Beef Rib Dinner" },
                    { 252, 0, "Casein protein blended with whole milk, banana, and a tablespoon of peanut butter", 9, 450, 52m, 32m, 3, "Night Shake" }
                });

            migrationBuilder.CreateIndex(
                name: "IX_PlanMeals_DietaryPlanId",
                table: "PlanMeals",
                column: "DietaryPlanId");

            migrationBuilder.CreateIndex(
                name: "IX_UserDietaryPlans_DietaryPlanId",
                table: "UserDietaryPlans",
                column: "DietaryPlanId");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "PlanMeals");

            migrationBuilder.DropTable(
                name: "UserDietaryPlans");

            migrationBuilder.DropTable(
                name: "DietaryPlans");
        }
    }
}
