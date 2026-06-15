import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

String _formatSleep(double decimal) {
  final h = decimal.floor();
  final m = ((decimal - h) * 60).round();
  if (h == 0 && m == 0) return '0m';
  if (h == 0) return '${m}m';
  if (m == 0) return '${h}h';
  return '${h}h ${m}m';
}

class HealthStats extends StatelessWidget {
  final double sleepHours;
  final int steps;
  final ValueChanged<double> onSleepSaved;
  final ValueChanged<int> onStepsSaved;

  const HealthStats({
    super.key,
    required this.sleepHours,
    required this.steps,
    required this.onSleepSaved,
    required this.onStepsSaved,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SleepCard(sleepHours: sleepHours, onSaved: onSleepSaved),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _StepsCard(steps: steps, onSaved: onStepsSaved),
        ),
      ],
    );
  }
}

// ─── Sleep card ───────────────────────────────────────────────────────────────

class _SleepCard extends StatelessWidget {
  final double sleepHours;
  final ValueChanged<double> onSaved;

  const _SleepCard({required this.sleepHours, required this.onSaved});

  void _open(BuildContext context) => showDialog<void>(
        context: context,
        builder: (_) => _SleepDialog(initial: sleepHours, onSave: onSaved),
      );

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _open(context),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFFEFCE8),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.nightlight_round, color: Color(0xFF78350F)),
                const Spacer(),
                Icon(Icons.edit_outlined, size: 14, color: Colors.grey.shade400),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              _formatSleep(sleepHours),
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: Color(0xFF78350F),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Sleep Quality',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Steps card ───────────────────────────────────────────────────────────────

class _StepsCard extends StatelessWidget {
  final int steps;
  final ValueChanged<int> onSaved;

  const _StepsCard({required this.steps, required this.onSaved});

  void _open(BuildContext context) => showDialog<void>(
        context: context,
        builder: (_) => _StepsDialog(initial: steps, onSave: onSaved),
      );

  @override
  Widget build(BuildContext context) {
    final double progress = (steps / 8000).clamp(0.0, 1.0);
    return GestureDetector(
      onTap: () => _open(context),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1F2),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.directions_walk, color: Color(0xFF9F1239)),
                const Spacer(),
                Icon(Icons.edit_outlined, size: 14, color: Colors.grey.shade400),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              steps.toString(),
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: Color(0xFF9F1239),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Steps Today',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                color: const Color(0xFF9F1239),
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${(progress * 100).round()}% of daily goal',
              style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Sleep dialog (hour + minute spinners) ────────────────────────────────────

class _SleepDialog extends StatefulWidget {
  final double initial;
  final ValueChanged<double> onSave;

  const _SleepDialog({required this.initial, required this.onSave});

  @override
  State<_SleepDialog> createState() => _SleepDialogState();
}

class _SleepDialogState extends State<_SleepDialog> {
  static const _kBg    = Color(0xFFFEFCE8);
  static const _kColor = Color(0xFF78350F);

  late int _hours;
  late int _minutes;

  @override
  void initState() {
    super.initState();
    final h = widget.initial.floor();
    final m = ((widget.initial - h) * 60).round();
    _hours   = h.clamp(0, 23);
    _minutes = (m ~/ 5 * 5).clamp(0, 55);
  }

  double get _decimal => _hours + _minutes / 60;
  String get _preview => _formatSleep(_decimal);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Coloured header
          Container(
            color: _kBg,
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
            width: double.infinity,
            child: Column(
              children: [
                const Icon(Icons.nightlight_round, size: 36, color: _kColor),
                const SizedBox(height: 8),
                const Text(
                  'Sleep Quality',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: _kColor),
                ),
                const SizedBox(height: 4),
                Text(_preview, style: const TextStyle(color: _kColor, fontSize: 14)),
              ],
            ),
          ),
          // Spinners
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _Spinner(
                  value: _hours,
                  label: 'Hours',
                  onUp:   () => setState(() => _hours = (_hours + 1).clamp(0, 23)),
                  onDown: () => setState(() => _hours = (_hours - 1).clamp(0, 23)),
                ),
                const Padding(
                  padding: EdgeInsets.only(bottom: 36),
                  child: Text(':', style: TextStyle(fontSize: 44, fontWeight: FontWeight.w300, color: Colors.black38)),
                ),
                _Spinner(
                  value: _minutes,
                  label: 'Minutes',
                  onUp:   () => setState(() => _minutes = (_minutes + 5) % 60),
                  onDown: () => setState(() => _minutes = (_minutes - 5 + 60) % 60),
                ),
              ],
            ),
          ),
          // Actions
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: _kColor),
                    onPressed: () {
                      widget.onSave(_decimal);
                      Navigator.pop(context);
                    },
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Steps dialog (slider + exact text field) ─────────────────────────────────

class _StepsDialog extends StatefulWidget {
  final int initial;
  final ValueChanged<int> onSave;

  const _StepsDialog({required this.initial, required this.onSave});

  @override
  State<_StepsDialog> createState() => _StepsDialogState();
}

class _StepsDialogState extends State<_StepsDialog> {
  static const _kBg    = Color(0xFFFFF1F2);
  static const _kColor = Color(0xFF9F1239);
  static const _kMax   = 100000;

  late int _steps;
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _steps      = widget.initial;
    _controller = TextEditingController(text: widget.initial.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _setSteps(int v) => setState(() => _steps = v.clamp(0, _kMax));

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Coloured header
          Container(
            color: _kBg,
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
            width: double.infinity,
            child: Column(
              children: [
                const Icon(Icons.directions_walk, size: 36, color: _kColor),
                const SizedBox(height: 8),
                const Text(
                  'Steps Today',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: _kColor),
                ),
                const SizedBox(height: 4),
                Text('$_steps steps', style: const TextStyle(color: _kColor, fontSize: 14)),
              ],
            ),
          ),
          // Body
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Text(
                  _steps.toString(),
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 12),
                Slider(
                  value: _steps.toDouble().clamp(0, 30000),
                  min: 0,
                  max: 30000,
                  divisions: 300,
                  activeColor: _kColor,
                  onChanged: (v) {
                    _setSteps(v.round());
                    _controller.text = _steps.toString();
                  },
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('0', style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
                    Text('30,000', style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _controller,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: 'Exact step count',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onChanged: (text) {
                    final v = int.tryParse(text) ?? 0;
                    _setSteps(v);
                  },
                ),
              ],
            ),
          ),
          // Actions
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(backgroundColor: _kColor),
                    onPressed: () {
                      widget.onSave(_steps);
                      Navigator.pop(context);
                    },
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Spinner (used by _SleepDialog) ──────────────────────────────────────────

class _Spinner extends StatelessWidget {
  final int value;
  final String label;
  final VoidCallback onUp;
  final VoidCallback onDown;

  const _Spinner({
    required this.value,
    required this.label,
    required this.onUp,
    required this.onDown,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        IconButton(
          onPressed: onUp,
          icon: const Icon(Icons.keyboard_arrow_up),
          iconSize: 36,
        ),
        Text(
          value.toString().padLeft(2, '0'),
          style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800),
        ),
        IconButton(
          onPressed: onDown,
          icon: const Icon(Icons.keyboard_arrow_down),
          iconSize: 36,
        ),
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            color: Colors.grey.shade500,
          ),
        ),
      ],
    );
  }
}
