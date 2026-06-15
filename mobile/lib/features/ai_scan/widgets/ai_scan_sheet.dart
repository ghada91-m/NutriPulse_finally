import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_theme.dart';
import '../../home/services/home_service.dart';
import '../models/ai_prediction.dart';
import '../services/ai_scan_service.dart';

// ---------------------------------------------------------------------------
// Step enum
// ---------------------------------------------------------------------------

enum _Step { idle, predicting, result, correcting, adding, done }

// ---------------------------------------------------------------------------
// Public entry point
// ---------------------------------------------------------------------------

void showAiScanSheet(BuildContext context, {required VoidCallback onMealAdded}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _AiScanSheet(onMealAdded: onMealAdded),
  );
}

// ---------------------------------------------------------------------------
// Sheet widget
// ---------------------------------------------------------------------------

class _AiScanSheet extends StatefulWidget {
  final VoidCallback onMealAdded;
  const _AiScanSheet({required this.onMealAdded});

  @override
  State<_AiScanSheet> createState() => _AiScanSheetState();
}

class _AiScanSheetState extends State<_AiScanSheet> {
  final _picker = ImagePicker();
  final _gramsController = TextEditingController(text: '100');

  _Step _step = _Step.idle;
  File? _imageFile;
  AiPrediction? _prediction;
  String? _error;

  // Correction state
  List<String> _categories = [];
  String? _correctionLabel;
  bool _correcting = false;

  @override
  void dispose() {
    _gramsController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Image picking (camera or gallery)
  // ---------------------------------------------------------------------------

  Future<void> _pickImage(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      imageQuality: 85,
      preferredCameraDevice: CameraDevice.rear,
    );
    if (picked == null || !mounted) return;

    final file = File(picked.path);
    setState(() {
      _imageFile = file;
      _step = _Step.predicting;
      _error = null;
      _prediction = null;
    });

    try {
      final result = await AiScanService.instance.predict(file);
      if (!mounted) return;
      setState(() {
        _prediction = result;
        _step = _Step.result;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not reach the AI server. Please try again.';
        _step = _Step.idle;
      });
    }
  }

  // ---------------------------------------------------------------------------
  // Add to meal log
  // ---------------------------------------------------------------------------

  Future<void> _addMeal() async {
    final prediction = _prediction;
    if (prediction == null) return;

    setState(() {
      _step = _Step.adding;
      _error = null;
    });

    final gramsNum = double.tryParse(_gramsController.text) ?? 100;
    final grams = gramsNum.clamp(1, 10000);

    try {
      // Server-side search using ?q= — much cheaper than fetching all
      final foodName = prediction.food.replaceAll('_', ' ');
      final matches = await HomeService.instance.searchIngredients(foodName);

      if (!mounted) return;

      // Prefer exact name match, otherwise take the first result
      final match = matches.isEmpty
          ? null
          : matches.firstWhere(
              (i) => i.name.toLowerCase() == foodName.toLowerCase(),
              orElse: () => matches.first,
            );

      if (match != null) {
        await HomeService.instance.addMeal(
          name: match.name,
          ingredients: [
            {'ingredientId': match.id, 'quantityGrams': grams},
          ],
        );
        if (!mounted) return;
        setState(() => _step = _Step.done);
        widget.onMealAdded();
      } else {
        if (!mounted) return;
        setState(() {
          _error =
              '"${prediction.displayName}" is not in the ingredient database yet. '
              'You can log it manually.';
          _step = _Step.result;
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Failed to save meal. Please try again.';
        _step = _Step.result;
      });
    }
  }

  // ---------------------------------------------------------------------------
  // Correction
  // ---------------------------------------------------------------------------

  Future<void> _openCorrection() async {
    if (_categories.isEmpty) {
      try {
        final cats = await AiScanService.instance.getCategories();
        if (!mounted) return;
        setState(() => _categories = cats);
      } catch (_) {
        if (!mounted) return;
        setState(() => _categories = []);
      }
    }
    if (!mounted) return;
    setState(() => _step = _Step.correcting);
  }

  Future<void> _submitCorrection() async {
    final label = _correctionLabel;
    final file = _imageFile;
    if (label == null || file == null) return;

    setState(() => _correcting = true);
    try {
      await AiScanService.instance.correct(file, label);
      if (!mounted) return;
      setState(() {
        _prediction = AiPrediction(
          food: label,
          source: 'memory',
          calories: _prediction?.calories,
          protein: _prediction?.protein,
          carbs: _prediction?.carbs,
          fat: _prediction?.fat,
        );
        _correctionLabel = null;
        _correcting = false;
        _step = _Step.result;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not save correction. Please try again.';
        _correcting = false;
      });
    }
  }

  void _reset() => setState(() {
        _step = _Step.idle;
        _imageFile = null;
        _prediction = null;
        _error = null;
        _correctionLabel = null;
        _gramsController.text = '100';
      });

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Container(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.92),
        decoration: BoxDecoration(
          color: tokens.cardSurface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Handle(),
            _SheetHeader(
              onClose: () => Navigator.of(context).pop(),
            ),
            const Divider(height: 1),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildImageArea(tokens),
                    const SizedBox(height: 20),
                    if (_error != null) ...[
                      _ErrorBanner(message: _error!),
                      const SizedBox(height: 16),
                    ],
                    _buildStepContent(tokens),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Image capture area ─────────────────────────────────────────────────────

  void _showPickerOptions() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _PickerOptionsSheet(
        onCamera: () {
          Navigator.pop(context);
          _pickImage(ImageSource.camera);
        },
        onGallery: () {
          Navigator.pop(context);
          _pickImage(ImageSource.gallery);
        },
      ),
    );
  }

  Widget _buildImageArea(AppColorTokens tokens) {
    return GestureDetector(
      onTap: _step == _Step.idle ? _showPickerOptions : null,
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          color: tokens.chipBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _step == _Step.idle
                ? Theme.of(context).colorScheme.primary
                : tokens.border,
            width: _step == _Step.idle ? 2 : 1,
            style: _step == _Step.idle
                ? BorderStyle.solid
                : BorderStyle.solid,
          ),
        ),
        clipBehavior: Clip.hardEdge,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_imageFile != null)
              Image.file(_imageFile!, fit: BoxFit.cover)
            else
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.camera_alt_outlined,
                    size: 48,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap to take a photo',
                    style: TextStyle(
                      fontSize: 14,
                      color: tokens.textSecondary,
                    ),
                  ),
                ],
              ),
            if (_step == _Step.predicting)
              Container(
                color: Colors.black54,
                child: const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // ── Step-specific content ─────────────────────────────────────────────────

  Widget _buildStepContent(AppColorTokens tokens) {
    switch (_step) {
      case _Step.idle:
      case _Step.predicting:
        return _TakePhotoButton(
          loading: _step == _Step.predicting,
          onTap: _step == _Step.idle ? _showPickerOptions : null,
        );

      case _Step.result:
        return _buildResultContent(tokens);

      case _Step.correcting:
        return _buildCorrectionContent(tokens);

      case _Step.adding:
        return const Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: CircularProgressIndicator(),
          ),
        );

      case _Step.done:
        return _buildDoneContent(tokens);
    }
  }

  Widget _buildResultContent(AppColorTokens tokens) {
    final p = _prediction!;
    final scheme = Theme.of(context).colorScheme;
    final gramsNum =
        double.tryParse(_gramsController.text)?.clamp(1, 10000) ?? 100;
    final factor = gramsNum / 100;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                p.displayName,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            if (p.source == 'memory')
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  'From memory',
                  style: TextStyle(
                    fontSize: 11,
                    color: scheme.onSecondaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (p.hasNutrition) ...[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: tokens.chipBackground,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Per 100 g',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: tokens.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _MacroChip(
                        '${p.calories!.round()} kcal', Colors.amber.shade700),
                    _MacroChip(
                        'Protein ${p.protein!.toStringAsFixed(1)}g',
                        Colors.blue),
                    _MacroChip(
                        'Carbs ${p.carbs!.toStringAsFixed(1)}g',
                        Colors.green),
                    _MacroChip(
                        'Fat ${p.fat!.toStringAsFixed(1)}g', Colors.orange),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    SizedBox(
                      width: 90,
                      child: TextField(
                        controller: _gramsController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Grams',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 10),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Estimated total',
                          style: TextStyle(
                            fontSize: 12,
                            color: tokens.textSecondary,
                          ),
                        ),
                        Text(
                          '${(p.calories! * factor).round()} kcal',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: _addMeal,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text(
                    'Add to Meal Log',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: _openCorrection,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Wrong?'),
                ),
              ),
            ],
          ),
        ] else ...[
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.amber.shade200),
            ),
            child: const Row(
              children: [
                Icon(Icons.warning_amber_rounded,
                    color: Colors.amber, size: 20),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Nutrition data not available for this food.',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _openCorrection,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text('Correct the food label'),
          ),
        ],
        const SizedBox(height: 12),
        Center(
          child: TextButton.icon(
            onPressed: _reset,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Scan again'),
            style: TextButton.styleFrom(
                foregroundColor: Colors.grey.shade600),
          ),
        ),
      ],
    );
  }

  Widget _buildCorrectionContent(AppColorTokens tokens) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Select the correct food so the AI can learn:',
          style: TextStyle(fontSize: 14, color: tokens.textSecondary),
        ),
        const SizedBox(height: 14),
        if (_categories.isEmpty)
          const Center(child: CircularProgressIndicator())
        else
          DropdownButtonFormField<String>(
            initialValue: _correctionLabel,
            hint: const Text('Choose correct food'),
            isExpanded: true,
            decoration: InputDecoration(
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
              filled: true,
            ),
            items: _categories
                .map(
                  (c) => DropdownMenuItem(
                    value: c,
                    child: Text(c.replaceAll('_', ' ')),
                  ),
                )
                .toList(),
            onChanged: (v) => setState(() => _correctionLabel = v),
          ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed:
                    _correctionLabel != null && !_correcting
                        ? _submitCorrection
                        : null,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: _correcting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Submit Correction',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
              ),
            ),
            const SizedBox(width: 10),
            OutlinedButton(
              onPressed:
                  _correcting ? null : () => setState(() => _step = _Step.result),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    vertical: 14, horizontal: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('Cancel'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDoneContent(AppColorTokens tokens) {
    return Column(
      children: [
        const SizedBox(height: 8),
        const Icon(Icons.check_circle_outline,
            size: 64, color: Color(0xff2E7D32)),
        const SizedBox(height: 12),
        const Text(
          'Meal logged!',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          '${_prediction?.displayName ?? 'Your meal'} has been added to today\'s log.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: tokens.textSecondary),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton(
              onPressed: _reset,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('Scan another'),
            ),
            const SizedBox(width: 12),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text(
                'Done',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Picker options bottom sheet
// ---------------------------------------------------------------------------

class _PickerOptionsSheet extends StatelessWidget {
  final VoidCallback onCamera;
  final VoidCallback onGallery;

  const _PickerOptionsSheet({
    required this.onCamera,
    required this.onGallery,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: BoxDecoration(
        color: tokens.cardSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Text(
            'Add Photo',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _PickerOption(
                  icon: Icons.camera_alt_outlined,
                  label: 'Camera',
                  onTap: onCamera,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _PickerOption(
                  icon: Icons.photo_library_outlined,
                  label: 'Gallery',
                  onTap: onGallery,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PickerOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PickerOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tokens = context.appColors;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: tokens.chipBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: tokens.border),
        ),
        child: Column(
          children: [
            Icon(icon, size: 32, color: scheme.primary),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Private sub-widgets
// ---------------------------------------------------------------------------

class _Handle extends StatelessWidget {
  const _Handle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: const EdgeInsets.only(top: 12, bottom: 8),
        width: 40,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  final VoidCallback onClose;
  const _SheetHeader({required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 8, 12),
      child: Row(
        children: [
          const Expanded(
            child: Row(
              children: [
                Icon(Icons.camera_alt_outlined, size: 22),
                SizedBox(width: 10),
                Text(
                  'AI Food Scanner',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: onClose,
          ),
        ],
      ),
    );
  }
}

class _TakePhotoButton extends StatelessWidget {
  final bool loading;
  final VoidCallback? onTap;

  const _TakePhotoButton({required this.loading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: onTap,
      icon: loading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : const Icon(Icons.camera_alt),
      label: Text(loading ? 'Analyzing...' : 'Take Photo'),
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}

class _MacroChip extends StatelessWidget {
  final String label;
  final Color color;

  const _MacroChip(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(color: Colors.red, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
