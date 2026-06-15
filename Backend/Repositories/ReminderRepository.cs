using Microsoft.EntityFrameworkCore;
using NutriPulse.Common;
using NutriPulse.Contracts.Reminders;
using NutriPulse.Data;
using NutriPulse.Models;

namespace NutriPulse.Repositories;

public sealed class ReminderRepository(ApplicationDbContext db) : IReminderRepository
{
    public async Task<IReadOnlyList<Reminder>> GetAllAsync(string userId) =>
        await db.Reminders
            .Where(r => r.UserId == userId)
            .OrderBy(r => r.Id)
            .ToListAsync();

    public async Task<Reminder?> GetByIdAsync(int id, string userId) =>
        await db.Reminders.FirstOrDefaultAsync(r => r.Id == id && r.UserId == userId);

    public async Task<Reminder> CreateAsync(string userId, CreateReminderRequest request)
    {
        var reminder = new Reminder
        {
            UserId = userId,
            Title = request.Title,
            Description = request.Description,
            IsEnabled = request.IsEnabled,
            ScheduledTime = request.ScheduledTime,
            ScheduledDate = request.IsDaily ? null : request.ScheduledDate,
            IsDaily = request.IsDaily,
        };

        db.Reminders.Add(reminder);
        await db.SaveChangesAsync();
        return reminder;
    }

    public async Task<ServiceResult<Reminder>> UpdateAsync(int id, string userId, UpdateReminderRequest request)
    {
        var reminder = await db.Reminders.FirstOrDefaultAsync(r => r.Id == id && r.UserId == userId);
        if (reminder is null) return ServiceResult<Reminder>.NotFound();

        reminder.Title = request.Title;
        reminder.Description = request.Description;
        reminder.IsEnabled = request.IsEnabled;
        reminder.ScheduledTime = request.ScheduledTime;
        reminder.ScheduledDate = request.IsDaily ? null : request.ScheduledDate;
        reminder.IsDaily = request.IsDaily;

        await db.SaveChangesAsync();
        return ServiceResult<Reminder>.Success(reminder);
    }

    public async Task<bool> ToggleAsync(int id, string userId)
    {
        var reminder = await db.Reminders.FirstOrDefaultAsync(r => r.Id == id && r.UserId == userId);
        if (reminder is null) return false;

        reminder.IsEnabled = !reminder.IsEnabled;
        await db.SaveChangesAsync();
        return true;
    }

    public async Task<ServiceResult<bool>> DeleteAsync(int id, string userId)
    {
        var reminder = await db.Reminders.FirstOrDefaultAsync(r => r.Id == id && r.UserId == userId);
        if (reminder is null) return ServiceResult<bool>.NotFound();
        if (reminder.IsDefault) return ServiceResult<bool>.Failure("Default reminders cannot be deleted.");

        db.Reminders.Remove(reminder);
        await db.SaveChangesAsync();
        return ServiceResult<bool>.Success(true);
    }

    public async Task SeedDefaultRemindersAsync(string userId)
    {
        var defaults = new[]
        {
            new Reminder
            {
                UserId       = userId,
                Title        = "Drink Water",
                Description  = "Stay hydrated — drink a glass of water.",
                IsEnabled    = true,
                ScheduledTime = new TimeOnly(8, 0),
                IsDaily      = true,
                IsDefault    = true,
            },
            new Reminder
            {
                UserId        = userId,
                Title         = "Drink Water",
                Description   = "Afternoon hydration — drink a glass of water.",
                IsEnabled     = true,
                ScheduledTime = new TimeOnly(15, 0),
                IsDaily       = true,
                IsDefault     = true,
            },
            new Reminder
            {
                UserId        = userId,
                Title         = "Measure Your Weight",
                Description   = "Weigh yourself before breakfast for an accurate reading.",
                IsEnabled     = true,
                ScheduledTime = new TimeOnly(7, 0),
                IsDaily       = true,
                IsDefault     = true,
            },
            new Reminder
            {
                UserId        = userId,
                Title         = "Log Your Daily Steps",
                Description   = "Don't forget to record how many steps you walked today.",
                IsEnabled     = true,
                ScheduledTime = new TimeOnly(21, 0),
                IsDaily       = true,
                IsDefault     = true,
            },
            new Reminder
            {
                UserId        = userId,
                Title         = "Log Your Sleep Hours",
                Description   = "Record how many hours you slept last night.",
                IsEnabled     = true,
                ScheduledTime = new TimeOnly(22, 30),
                IsDaily       = true,
                IsDefault     = true,
            },
        };

        db.Reminders.AddRange(defaults);
        await db.SaveChangesAsync();
    }
}
