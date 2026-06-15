using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace NutriPulse.Migrations
{
    /// <inheritdoc />
    public partial class AddReminderIsDefault : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<bool>(
                name: "IsDefault",
                table: "Reminders",
                type: "bit",
                nullable: false,
                defaultValue: false);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "IsDefault",
                table: "Reminders");
        }
    }
}
