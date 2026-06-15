import 'package:flutter_test/flutter_test.dart';
import 'package:nutripulse/features/reminders/models/reminder_model.dart';

void main() {
  test('ReminderModel parses API JSON', () {
    final reminder = ReminderModel.fromJson({
      'id': 1,
      'title': 'Breakfast',
      'description': '',
      'isEnabled': true,
      'scheduledTime': '08:00:00',
      'scheduledDate': null,
      'isDaily': true,
    });

    expect(reminder.id, 1);
    expect(reminder.title, 'Breakfast');
    expect(reminder.description, isNull);
    expect(reminder.isDaily, isTrue);
    expect(reminder.timeParts, (hour: 8, minute: 0));
  });
}
