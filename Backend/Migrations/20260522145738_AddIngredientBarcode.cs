using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace NutriPulse.Migrations
{
    /// <inheritdoc />
    public partial class AddIngredientBarcode : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "Barcode",
                table: "Ingredients",
                type: "nvarchar(50)",
                maxLength: 50,
                nullable: true);

            migrationBuilder.CreateIndex(
                name: "IX_Ingredients_Barcode",
                table: "Ingredients",
                column: "Barcode",
                unique: true,
                filter: "[Barcode] IS NOT NULL");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_Ingredients_Barcode",
                table: "Ingredients");

            migrationBuilder.DropColumn(
                name: "Barcode",
                table: "Ingredients");
        }
    }
}
