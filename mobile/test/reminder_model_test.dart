import 'package:flutter_test/flutter_test.dart';
import 'package:nutripulse/features/reminders/models/reminder_model.dart';

void main() {
  group('ReminderModel scheduling parsers', () {
    test('parses API time values', () {
      expect(ReminderModel.parseScheduledTime('08:30:00'), (
        hour: 8,
        minute: 30,
      ));
      expect(ReminderModel.parseScheduledTime('23:59'), (hour: 23, minute: 59));
    });

    test('parses API date values', () {
      expect(
        ReminderModel.parseScheduledDate('2026-06-10'),
        DateTime(2026, 6, 10),
      );
      expect(
        ReminderModel.parseScheduledDate('2026-06-10T00:00:00'),
        DateTime(2026, 6, 10),
      );
    });

    test('builds a local one-time date time', () {
      const reminder = ReminderModel(
        id: 7,
        title: 'Drink water',
        isEnabled: true,
        scheduledTime: '14:05:00',
        scheduledDate: '2026-06-10',
        isDaily: false,
      );

      expect(reminder.oneTimeDateTime, DateTime(2026, 6, 10, 14, 5));
    });

    test('rejects invalid date and time values', () {
      expect(
        () => ReminderModel.parseScheduledTime('25:00:00'),
        throwsA(isA<FormatException>()),
      );
      expect(
        () => ReminderModel.parseScheduledDate('2026-02-31'),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
