import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/reminder_model.dart';
import '../services/reminder_service.dart';

class AddReminderSheet extends StatefulWidget {
  final ReminderModel? initial;

  const AddReminderSheet({super.key, this.initial});

  @override
  State<AddReminderSheet> createState() => _AddReminderSheetState();
}

class _AddReminderSheetState extends State<AddReminderSheet> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  TimeOfDay _time = TimeOfDay.now();
  DateTime? _date;
  bool _isDaily = false;
  bool _isEnabled = true;
  bool _saving = false;
  String? _error;

  bool get _isEdit => widget.initial != null;
  bool get _isDefault => widget.initial?.isDefault ?? false;

  @override
  void initState() {
    super.initState();
    final r = widget.initial;
    if (r != null) {
      _titleController.text = r.title;
      _descController.text = r.description ?? '';
      final parts = r.timeParts;
      _time = TimeOfDay(hour: parts.hour, minute: parts.minute);
      _isDaily = r.isDaily;
      _isEnabled = r.isEnabled;
      _date = r.date;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  DateTime? get _oneTimeDateTime {
    if (_isDaily || _date == null) return null;
    return DateTime(
      _date!.year,
      _date!.month,
      _date!.day,
      _time.hour,
      _time.minute,
    );
  }

  bool get _isOneTimeInPast {
    final scheduled = _oneTimeDateTime;
    return scheduled != null && !scheduled.isAfter(DateTime.now());
  }

  String? get _scheduleValidationMessage {
    if (_isDaily) return null;
    if (_date == null) return 'Pick a date for this one-time reminder.';
    if (_isOneTimeInPast) return 'Pick a future date and time.';
    return null;
  }

  bool get _canSubmit =>
      _titleController.text.trim().isNotEmpty &&
      _scheduleValidationMessage == null;

  Map<String, dynamic> _buildPayload() {
    final h = _time.hour.toString().padLeft(2, '0');
    final m = _time.minute.toString().padLeft(2, '0');
    String? dateStr;
    if (!_isDaily && _date != null) {
      final y = _date!.year;
      final mo = _date!.month.toString().padLeft(2, '0');
      final d = _date!.day.toString().padLeft(2, '0');
      dateStr = '$y-$mo-$d';
    }
    return {
      'title': _titleController.text.trim(),
      'description': _descController.text.trim(),
      'isEnabled': _isEnabled,
      'scheduledTime': '$h:$m:00',
      'scheduledDate': dateStr,
      'isDaily': _isDaily,
    };
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null) {
      setState(() {
        _time = picked;
        _error = null;
      });
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final initialDate = _date == null || _date!.isBefore(today)
        ? today
        : _date!;
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: today,
      lastDate: now.add(const Duration(days: 365 * 5)),
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _error = null;
      });
    }
  }

  Future<void> _submit() async {
    if (!_canSubmit) {
      setState(() {
        _error = _scheduleValidationMessage ?? 'Add a title for this reminder.';
      });
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      ReminderModel result;
      if (_isEdit) {
        result = await ReminderService.update(
          widget.initial!.id,
          _buildPayload(),
        );
      } else {
        result = await ReminderService.create(_buildPayload());
      }
      if (mounted) Navigator.pop(context, result);
    } catch (_) {
      setState(() => _error = 'Failed to save reminder. Please try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final scheduleError = _scheduleValidationMessage;

    return Container(
      padding: EdgeInsets.fromLTRB(24, 12, 24, bottom + 24),
      decoration: BoxDecoration(
        color: tokens.cardSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            Text(
              _isEdit ? 'Edit Reminder' : 'New Reminder',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: tokens.textPrimary,
              ),
            ),

            const SizedBox(height: 20),

            if (_isDefault) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade100),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lock_outline,
                        color: Colors.blue.shade600, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Default reminder — only the time and enabled state can be changed.',
                        style: TextStyle(
                            color: Colors.blue.shade700, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            if (_error != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _error!,
                  style: TextStyle(color: Colors.red.shade700, fontSize: 13),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Title
            _label(tokens, 'Title'),
            const SizedBox(height: 6),
            TextField(
              controller: _titleController,
              enabled: !_saving && !_isDefault,
              textCapitalization: TextCapitalization.sentences,
              decoration: _inputDecoration(tokens, scheme, 'e.g. Drink water'),
              onChanged: (_) => setState(() {}),
            ),

            const SizedBox(height: 16),

            // Description
            _label(tokens, 'Description (optional)'),
            const SizedBox(height: 6),
            TextField(
              controller: _descController,
              enabled: !_saving && !_isDefault,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: _inputDecoration(tokens, scheme, 'Add a note...'),
            ),

            const SizedBox(height: 16),

            // Time picker
            _label(tokens, 'Time'),
            const SizedBox(height: 6),
            InkWell(
              onTap: _saving ? null : _pickTime,
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: tokens.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: tokens.border),
                ),
                child: Row(
                  children: [
                    Icon(Icons.schedule, color: scheme.primary, size: 20),
                    const SizedBox(width: 10),
                    Text(
                      _time.format(context),
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: tokens.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Repeat daily toggle
            _ToggleRow(
              icon: Icons.repeat,
              label: 'Repeat daily',
              value: _isDaily,
              enabled: !_saving && !_isDefault,
              onChanged: (v) => setState(() {
                _isDaily = v;
                if (v) _date = null;
              }),
            ),

            // Date picker (hidden when daily)
            if (!_isDaily) ...[
              const SizedBox(height: 16),
              _label(tokens, 'Date'),
              const SizedBox(height: 6),
              InkWell(
                onTap: _saving ? null : _pickDate,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.background,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _date == null
                          ? Colors.red.shade200
                          : tokens.border,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        color: _date == null
                            ? Colors.red.shade300
                            : scheme.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        _date == null
                            ? 'Pick a date (required)'
                            : _formatDate(_date!),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: _date == null
                              ? Colors.red.shade300
                              : tokens.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],

            if (scheduleError != null) ...[
              const SizedBox(height: 8),
              Text(
                scheduleError,
                style: TextStyle(
                  color: Colors.red.shade700,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Enable toggle
            _ToggleRow(
              icon: Icons.notifications_active_outlined,
              label: 'Enable reminder',
              value: _isEnabled,
              enabled: !_saving,
              onChanged: (v) => setState(() => _isEnabled = v),
            ),

            const SizedBox(height: 28),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: (_saving || !_canSubmit) ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _saving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            _isEdit ? 'Save' : 'Create',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(AppColorTokens tokens, String text) => Text(
    text,
    style: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: tokens.textSecondary,
    ),
  );

  InputDecoration _inputDecoration(
    AppColorTokens tokens,
    ColorScheme scheme,
    String hint,
  ) => InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: tokens.textSecondary),
    filled: true,
    fillColor: tokens.background,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: tokens.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: tokens.border),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: scheme.primary, width: 1.5),
    ),
  );

  String _formatDate(DateTime d) {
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
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }
}

class _ToggleRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: tokens.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: tokens.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: scheme.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: tokens.textPrimary,
              ),
            ),
          ),
          // Colors handled by AppTheme's switchTheme
          Switch(
            value: value,
            onChanged: enabled ? onChanged : null,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ],
      ),
    );
  }
}
