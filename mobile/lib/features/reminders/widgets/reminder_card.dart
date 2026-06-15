import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/reminder_model.dart';

const _palettes = [
  (bg: Color(0xFFE8F5E9), fg: Color(0xFF2E7D32)),
  (bg: Color(0xFFE0F2F1), fg: Color(0xFF00695C)),
  (bg: Color(0xFFFFFDE7), fg: Color(0xFFF57F17)),
  (bg: Color(0xFFFFF3E0), fg: Color(0xFFE65100)),
  (bg: Color(0xFFEDE7F6), fg: Color(0xFF512DA8)),
  (bg: Color(0xFFFCE4EC), fg: Color(0xFFAD1457)),
  (bg: Color(0xFFE3F2FD), fg: Color(0xFF1565C0)),
];

String _scheduleLabel(ReminderModel r) {
  final parts = r.timeParts;
  final hour = parts.hour;
  final minute = parts.minute;
  final isPm = hour >= 12;
  final h12 = hour % 12 == 0 ? 12 : hour % 12;
  final minStr = minute.toString().padLeft(2, '0');
  final timeStr = '$h12:$minStr ${isPm ? 'PM' : 'AM'}';

  if (r.isDaily) return 'Daily at $timeStr';
  final date = r.date;
  if (date != null) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day} at $timeStr';
  }
  return timeStr;
}

class ReminderCard extends StatelessWidget {
  final ReminderModel reminder;
  final bool toggling;
  final ValueChanged<bool> onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ReminderCard({
    super.key,
    required this.reminder,
    required this.toggling,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final palette = _palettes[reminder.id % _palettes.length];

    return Dismissible(
      key: ValueKey(reminder.id),
      direction: reminder.isDefault
          ? DismissDirection.none
          : DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(18),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline, color: Colors.white, size: 26),
      ),
      child: AnimatedOpacity(
        opacity: toggling ? 0.55 : 1,
        duration: const Duration(milliseconds: 200),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: tokens.cardSurface,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Colored avatar
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: palette.bg,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  reminder.isDaily ? Icons.repeat : Icons.alarm,
                  color: palette.fg,
                  size: 22,
                ),
              ),

              const SizedBox(width: 12),

              // Title + schedule chip + optional description
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            reminder.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: tokens.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (reminder.isDefault) ...[
                          const SizedBox(width: 5),
                          Tooltip(
                            message:
                                'Default reminder — only time is editable',
                            child: Icon(
                              Icons.lock_outline,
                              size: 13,
                              color: tokens.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: reminder.isDaily
                            ? tokens.chipBackground
                            : tokens.border,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _scheduleLabel(reminder),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: reminder.isDaily
                              ? scheme.primary
                              : tokens.textSecondary,
                        ),
                      ),
                    ),
                    if (reminder.description != null &&
                        reminder.description!.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        reminder.description!,
                        style: TextStyle(
                          fontSize: 12,
                          color: tokens.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),

              // Edit button
              IconButton(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined, size: 20),
                color: scheme.primary,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
              ),

              // Delete button — hidden for default reminders
              if (!reminder.isDefault)
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, size: 20),
                  color: Colors.red.shade400,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                ),

              // Enable/disable toggle — colors handled by AppTheme's switchTheme
              Switch(
                value: reminder.isEnabled,
                onChanged: toggling ? null : onToggle,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
