import 'package:flutter/material.dart';

import '../../../core/services/profile_service.dart';
import '../../../core/storage/app_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/user_model.dart';

// Backend enum mappings
const _genderOptions = [
  _Option(label: 'Male', value: 0),
  _Option(label: 'Female', value: 1),
];

const _goalOptions = [
  _Option(label: 'Weight Loss', value: 0),
  _Option(label: 'Maintenance', value: 1),
  _Option(label: 'Weight Gain', value: 2),
];

int _genderToInt(String g) => g == 'Male' ? 0 : 1;
String _genderFromInt(int v) => v == 0 ? 'Male' : 'Female';

int _goalToInt(String g) {
  if (g == 'Weight Loss') return 0;
  if (g == 'Weight Gain') return 2;
  return 1;
}

String _goalFromInt(int v) {
  if (v == 0) return 'Weight Loss';
  if (v == 2) return 'Weight Gain';
  return 'Maintain Weight';
}

/// Shows the edit-profile modal bottom sheet and returns the updated [UserModel]
/// on success, or null if the user cancelled.
Future<UserModel?> showEditProfileSheet(
  BuildContext context,
  UserModel current,
) {
  return showModalBottomSheet<UserModel>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _EditProfileSheet(current: current),
  );
}

class _EditProfileSheet extends StatefulWidget {
  final UserModel current;
  const _EditProfileSheet({required this.current});

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  final _formKey = GlobalKey<FormState>();
  final _profileService = ProfileService();

  late int _gender;
  late int _goal;
  late final TextEditingController _ageCtrl;
  late final TextEditingController _weightCtrl;
  late final TextEditingController _heightCtrl;

  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _gender = _genderToInt(widget.current.gender);
    _goal = _goalToInt(widget.current.goal);
    _ageCtrl = TextEditingController(text: widget.current.age.toString());
    _weightCtrl = TextEditingController(
        text: widget.current.weight.toStringAsFixed(1));
    _heightCtrl = TextEditingController(
        text: widget.current.height.toStringAsFixed(0));
  }

  @override
  void dispose() {
    _ageCtrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final age = int.parse(_ageCtrl.text.trim());
      final weight = double.parse(_weightCtrl.text.trim());
      final height = double.parse(_heightCtrl.text.trim());

      await _profileService.updateProfile(
        gender: _gender,
        age: age,
        weightKg: weight,
        heightCm: height,
        goal: _goal,
      );

      // Persist to local preferences
      await AppPreferences.setGender(_genderFromInt(_gender));
      await AppPreferences.setAge(age);
      await AppPreferences.setWeight(weight);
      await AppPreferences.setHeight(height);
      await AppPreferences.setGoal(_goalFromInt(_goal));

      if (mounted) {
        Navigator.of(context).pop(AppPreferences.getUser());
      }
    } catch (e) {
      setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      decoration: BoxDecoration(
        color: tokens.cardSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Drag handle
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: tokens.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            Text(
              'Edit Health Profile',
              style: TextStyle(
                color: tokens.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 20),

            if (_error != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _error!,
                  style: TextStyle(color: scheme.onErrorContainer, fontSize: 13),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Gender
            _DropdownField(
              label: 'Gender',
              value: _gender,
              options: _genderOptions,
              onChanged: (v) => setState(() => _gender = v),
              tokens: tokens,
            ),
            const SizedBox(height: 14),

            // Age
            _NumberField(
              controller: _ageCtrl,
              label: 'Age (years)',
              tokens: tokens,
              validator: (v) {
                final n = int.tryParse(v ?? '');
                if (n == null || n < 1 || n > 150) return 'Enter a valid age';
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Weight
            _NumberField(
              controller: _weightCtrl,
              label: 'Weight (kg)',
              tokens: tokens,
              decimal: true,
              validator: (v) {
                final n = double.tryParse(v ?? '');
                if (n == null || n < 1 || n > 500) return 'Enter a valid weight';
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Height
            _NumberField(
              controller: _heightCtrl,
              label: 'Height (cm)',
              tokens: tokens,
              decimal: true,
              validator: (v) {
                final n = double.tryParse(v ?? '');
                if (n == null || n < 1 || n > 300) return 'Enter a valid height';
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Goal
            _DropdownField(
              label: 'Goal',
              value: _goal,
              options: _goalOptions,
              onChanged: (v) => setState(() => _goal = v),
              tokens: tokens,
            ),
            const SizedBox(height: 24),

            // Action buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _submitting ? null : () => Navigator.of(context).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: tokens.textSecondary,
                      side: BorderSide(color: tokens.border),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _submitting ? null : _save,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _submitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Save', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Internal helpers ──────────────────────────────────────────────────────────

class _Option {
  final String label;
  final int value;
  const _Option({required this.label, required this.value});
}

class _DropdownField extends StatelessWidget {
  final String label;
  final int value;
  final List<_Option> options;
  final ValueChanged<int> onChanged;
  final AppColorTokens tokens;

  const _DropdownField({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    required this.tokens,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      initialValue: value,
      decoration: _inputDecoration(label, tokens),
      dropdownColor: tokens.cardSurface,
      style: TextStyle(color: tokens.textPrimary, fontSize: 15),
      items: options
          .map((o) => DropdownMenuItem(value: o.value, child: Text(o.label)))
          .toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}

class _NumberField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final AppColorTokens tokens;
  final bool decimal;
  final String? Function(String?)? validator;

  const _NumberField({
    required this.controller,
    required this.label,
    required this.tokens,
    this.decimal = false,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: decimal),
      style: TextStyle(color: tokens.textPrimary, fontSize: 15),
      decoration: _inputDecoration(label, tokens),
      validator: validator,
    );
  }
}

InputDecoration _inputDecoration(String label, AppColorTokens tokens) {
  return InputDecoration(
    labelText: label,
    labelStyle: TextStyle(color: tokens.textSecondary, fontSize: 14),
    filled: true,
    fillColor: tokens.chipBackground,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: tokens.border, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
    ),
  );
}
