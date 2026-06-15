typedef ReminderTimeParts = ({int hour, int minute});

class ReminderModel {
  final int id;
  final String title;
  final String? description;
  final bool isEnabled;
  final String scheduledTime; // "HH:mm:ss" from API
  final String? scheduledDate; // "YYYY-MM-DD" or null when isDaily
  final bool isDaily;
  /// System-seeded reminder. Time and enabled state are editable; deletion is blocked.
  final bool isDefault;

  const ReminderModel({
    required this.id,
    required this.title,
    this.description,
    required this.isEnabled,
    required this.scheduledTime,
    this.scheduledDate,
    required this.isDaily,
    this.isDefault = false,
  });

  factory ReminderModel.fromJson(Map<String, dynamic> json) => ReminderModel(
    id: json['id'] as int,
    title: json['title'] as String,
    description: (json['description'] as String?)?.isEmpty == true
        ? null
        : json['description'] as String?,
    isEnabled: json['isEnabled'] as bool,
    scheduledTime: json['scheduledTime'] as String,
    scheduledDate: json['scheduledDate'] as String?,
    isDaily: json['isDaily'] as bool,
    isDefault: json['isDefault'] as bool? ?? false,
  );

  ReminderTimeParts get timeParts => parseScheduledTime(scheduledTime);

  DateTime? get date => parseScheduledDate(scheduledDate);

  DateTime? get oneTimeDateTime {
    if (isDaily) return null;
    final parsedDate = date;
    if (parsedDate == null) return null;

    final parsedTime = timeParts;
    return DateTime(
      parsedDate.year,
      parsedDate.month,
      parsedDate.day,
      parsedTime.hour,
      parsedTime.minute,
    );
  }

  bool get isOneTimeExpired {
    final scheduled = oneTimeDateTime;
    return scheduled != null && !scheduled.isAfter(DateTime.now());
  }

  ReminderModel copyWith({bool? isEnabled}) => ReminderModel(
    id: id,
    title: title,
    description: description,
    isEnabled: isEnabled ?? this.isEnabled,
    scheduledTime: scheduledTime,
    scheduledDate: scheduledDate,
    isDaily: isDaily,
    isDefault: isDefault,
  );

  static ReminderTimeParts parseScheduledTime(String value) {
    final match = RegExp(
      r'^(\d{1,2}):(\d{2})(?::\d{2}(?:\.\d+)?)?$',
    ).firstMatch(value.trim());
    if (match == null) {
      throw FormatException('Invalid reminder time', value);
    }

    final hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    if (hour > 23 || minute > 59) {
      throw FormatException('Invalid reminder time', value);
    }

    return (hour: hour, minute: minute);
  }

  static DateTime? parseScheduledDate(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;

    final datePart = trimmed.split('T').first;
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(datePart);
    if (match == null) {
      throw FormatException('Invalid reminder date', value);
    }

    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    final date = DateTime(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      throw FormatException('Invalid reminder date', value);
    }

    return date;
  }
}
