using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace NutriPulse.Migrations
{
    /// <inheritdoc />
    public partial class AddReminderScheduling : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "IconBg",
                table: "Reminders");

            migrationBuilder.DropColumn(
                name: "IconColor",
                table: "Reminders");

            migrationBuilder.DropColumn(
                name: "IconName",
                table: "Reminders");

            migrationBuilder.AddColumn<bool>(
                name: "IsDaily",
                table: "Reminders",
                type: "bit",
                nullable: false,
                defaultValue: false);

            migrationBuilder.AddColumn<DateOnly>(
                name: "ScheduledDate",
                table: "Reminders",
                type: "date",
                nullable: true);

            migrationBuilder.AddColumn<TimeOnly>(
                name: "ScheduledTime",
                table: "Reminders",
                type: "time",
                nullable: false,
                defaultValue: new TimeOnly(0, 0, 0));
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "IsDaily",
                table: "Reminders");

            migrationBuilder.DropColumn(
                name: "ScheduledDate",
                table: "Reminders");

            migrationBuilder.DropColumn(
                name: "ScheduledTime",
                table: "Reminders");

            migrationBuilder.AddColumn<string>(
                name: "IconBg",
                table: "Reminders",
                type: "nvarchar(max)",
                nullable: false,
                defaultValue: "");

            migrationBuilder.AddColumn<string>(
                name: "IconColor",
                table: "Reminders",
                type: "nvarchar(max)",
                nullable: false,
                defaultValue: "");

            migrationBuilder.AddColumn<string>(
                name: "IconName",
                table: "Reminders",
                type: "nvarchar(max)",
                nullable: false,
                defaultValue: "");
        }
    }
}
