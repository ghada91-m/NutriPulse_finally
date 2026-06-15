import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/services/health_service.dart';
import '../../../core/storage/app_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../home/models/home_data_model.dart';
import '../../home/models/ingredient_model.dart';
import '../../home/services/home_service.dart';
import '../../home/widgets/add_meal_sheet.dart';
import '../widgets/ai_scan_sheet.dart';

const _kAvatarColors = [
  Color(0xff4CAF50),
  Color(0xff2196F3),
  Color(0xffFF9800),
  Color(0xff9C27B0),
  Color(0xffF44336),
  Color(0xff00BCD4),
];

// ===========================================================================
// Root screen
// ===========================================================================

class AiScanScreen extends StatefulWidget {
  const AiScanScreen({super.key});

  @override
  State<AiScanScreen> createState() => _AiScanScreenState();
}

class _AiScanScreenState extends State<AiScanScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  List<HomeMeal> _recentMeals = [];
  List<Ingredient> _searchResults = [];
  int _dailyCalories = 0;
  int _calorieGoal = 2200;

  bool _loadingMeals = true;
  bool _loadingIngredients = false;
  bool _barcodeScanning = false;
  Ingredient? _barcodeProduct;
  bool _barcodeNotFound = false;
  String? _lastBarcode;

  @override
  void initState() {
    super.initState();
    _calorieGoal = _computeGoalCalories();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  int _computeGoalCalories() {
    try {
      final user = AppPreferences.getUser();
      final bmr = HealthService.calculateBMR(
        gender: user.gender,
        weight: user.weight,
        height: user.height,
        age: user.age,
      );
      return HealthService.calculateCalories(
        lifestyle: user.lifestyle,
        bmr: bmr,
      ).round();
    } catch (_) {
      return 2200;
    }
  }

  Future<void> _loadData() async {
    setState(() => _loadingMeals = true);
    try {
      final homeData = await HomeService.instance.fetchHomeData();
      if (!mounted) return;
      setState(() {
        _recentMeals = homeData.meals;
        _dailyCalories = homeData.totalCalories;
        _loadingMeals = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingMeals = false);
    }
  }

  void _onSearchChanged(String query) {
    _debounce?.cancel();
    if (query.trim().isEmpty) {
      setState(() => _searchResults = []);
      return;
    }
    setState(() => _loadingIngredients = true);
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      try {
        final results = await HomeService.instance.searchIngredients(query.trim());
        if (!mounted) return;
        setState(() {
          _searchResults = results.take(10).toList();
          _loadingIngredients = false;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _loadingIngredients = false;
          _searchResults = [];
        });
      }
    });
  }

  Future<void> _openBarcodeScanner() async {
    final barcode = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const _BarcodeScanPage()),
    );
    final scannedBarcode = barcode?.trim();
    if (scannedBarcode == null || scannedBarcode.isEmpty || !mounted) return;
    setState(() {
      _barcodeScanning = true;
      _barcodeProduct = null;
      _barcodeNotFound = false;
      _lastBarcode = scannedBarcode;
    });
    try {
      final product =
          await HomeService.instance.fetchIngredientByBarcode(scannedBarcode);
      if (!mounted) return;
      setState(() {
        _barcodeProduct = product;
        _barcodeScanning = false;
      });
    } on DioException catch (error) {
      if (!mounted) return;
      if (error.response?.statusCode == 404) {
        setState(() {
          _barcodeNotFound = true;
          _barcodeScanning = false;
        });
        return;
      }
      setState(() => _barcodeScanning = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not look up this barcode. Please try again.')),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _barcodeScanning = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not look up this barcode. Please try again.')),
      );
    }
  }

  void _openAddMeal() => showAddMealSheet(context, onMealAdded: _loadData);

  void _handleAiScan() {
    showAiScanSheet(context, onMealAdded: _loadData);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final isSearching = _searchController.text.trim().isNotEmpty;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _loadData,
          color: scheme.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                Text(
                  'What are you eating?',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: tokens.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                _SearchBar(
                  controller: _searchController,
                  onChanged: (v) {
                    setState(() {});
                    _onSearchChanged(v);
                  },
                  onClear: () {
                    _searchController.clear();
                    setState(() => _searchResults = []);
                  },
                ),
                const SizedBox(height: 24),
                if (isSearching)
                  _buildSearchSection(tokens)
                else ...[
                  _buildQuickActions(tokens, scheme),
                  const SizedBox(height: 20),
                  if (_barcodeScanning) ...[
                    const _BarcodeLoadingCard(),
                    const SizedBox(height: 20),
                  ],
                  if (!_barcodeScanning &&
                      _barcodeNotFound &&
                      _lastBarcode != null) ...[
                    _BarcodeNotFoundCard(
                      barcode: _lastBarcode!,
                      onDismiss: () => setState(() {
                        _barcodeNotFound = false;
                        _lastBarcode = null;
                      }),
                    ),
                    const SizedBox(height: 20),
                  ],
                  if (!_barcodeScanning && _barcodeProduct != null) ...[
                    _BarcodeResultCard(
                      product: _barcodeProduct!,
                      scannedBarcode: _lastBarcode,
                      onDismiss: () => setState(() {
                        _barcodeProduct = null;
                        _lastBarcode = null;
                      }),
                    ),
                    const SizedBox(height: 20),
                  ],
                  _buildAiScanBanner(scheme),
                  const SizedBox(height: 24),
                  _buildRecentMealsSection(tokens, scheme),
                  const SizedBox(height: 24),
                  _buildDailyProgressCard(tokens, scheme),
                ],
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Section builders ──────────────────────────────────────────────────────

  Widget _buildSearchSection(AppColorTokens tokens) {
    if (_loadingIngredients) {
      return const Padding(
        padding: EdgeInsets.only(top: 32),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_searchResults.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: tokens.cardSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: tokens.border),
        ),
        child: Text(
          'No ingredients found for "${_searchController.text}"',
          textAlign: TextAlign.center,
          style: TextStyle(color: tokens.textSecondary),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SEARCH RESULTS',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: tokens.textSecondary,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 12),
        ...List.generate(
          _searchResults.length,
          (i) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _IngredientResultTile(
              ingredient: _searchResults[i],
              onAdd: _openAddMeal,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(AppColorTokens tokens, ColorScheme scheme) {
    return Row(
      children: [
        Expanded(
          child: _QuickActionCard(
            icon: Icons.qr_code_scanner,
            title: 'Barcode\nScanner',
            subtitle: 'Instant entry',
            iconBgColor: tokens.chipBackground,
            iconColor: scheme.primary,
            onTap: _openBarcodeScanner,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: _QuickActionCard(
            icon: Icons.edit_note,
            title: 'Add Meal\nManually',
            subtitle: 'Custom details',
            iconBgColor: Colors.blue.withValues(alpha: 0.12),
            iconColor: Colors.blue,
            onTap: _openAddMeal,
          ),
        ),
      ],
    );
  }

  Widget _buildAiScanBanner(ColorScheme scheme) {
    return GestureDetector(
      onTap: _handleAiScan,
      child: Container(
        height: 160,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xff1B5E20), Color(0xff2E7D32), Color(0xff43A047)],
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: scheme.primary.withValues(alpha: 0.25),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              top: -20,
              right: -20,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              top: 20,
              right: 40,
              child: Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const Positioned(
              top: 20,
              right: 20,
              child:
                  Icon(Icons.camera_alt, size: 44, color: Color(0x28FFFFFF)),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  const Text(
                    'Try AI Scan',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Just take a photo of your plate',
                    style: TextStyle(color: Color(0xCCFFFFFF), fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Launch',
                      style: TextStyle(
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentMealsSection(AppColorTokens tokens, ColorScheme scheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recently Added',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: tokens.textPrimary,
              ),
            ),
            if (_recentMeals.isNotEmpty)
              GestureDetector(
                onTap: () => setState(() => _recentMeals = []),
                child: Text(
                  'Clear All',
                  style: TextStyle(
                    color: scheme.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        if (_loadingMeals)
          Center(child: CircularProgressIndicator(color: scheme.primary))
        else if (_recentMeals.isEmpty)
          _buildEmptyMeals(tokens, scheme)
        else
          Column(
            children: [
              for (int i = 0; i < _recentMeals.length; i++) ...[
                _RecentMealTile(
                  meal: _recentMeals[i],
                  avatarColor: _kAvatarColors[i % _kAvatarColors.length],
                ),
                if (i < _recentMeals.length - 1) const SizedBox(height: 10),
              ],
            ],
          ),
      ],
    );
  }

  Widget _buildEmptyMeals(AppColorTokens tokens, ColorScheme scheme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: tokens.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        children: [
          Icon(Icons.restaurant, size: 40, color: tokens.textSecondary),
          const SizedBox(height: 10),
          Text(
            'No meals logged today yet.',
            style: TextStyle(color: tokens.textSecondary),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _openAddMeal,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Log Meal'),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyProgressCard(AppColorTokens tokens, ColorScheme scheme) {
    final progress = _calorieGoal > 0
        ? (_dailyCalories / _calorieGoal).clamp(0.0, 1.0)
        : 0.0;
    final pct = (progress * 100).round();
    final remaining = (_calorieGoal - _dailyCalories).clamp(0, _calorieGoal);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tokens.cardSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: tokens.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily Progress',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$_dailyCalories kcal tracked today',
                  style: TextStyle(fontSize: 13, color: tokens.textSecondary),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _ProgressStat(label: 'Goal', value: '$_calorieGoal'),
                    const SizedBox(width: 24),
                    _ProgressStat(
                      label: 'Left',
                      value: '$remaining',
                      highlight: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 88,
            height: 88,
            child: Stack(
              fit: StackFit.expand,
              children: [
                CircularProgressIndicator(
                  value: 1.0,
                  strokeWidth: 4,
                  color: tokens.border,
                ),
                CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 4,
                  color: scheme.primary,
                  strokeCap: StrokeCap.round,
                ),
                Center(
                  child: Text(
                    '$pct%',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: scheme.primary,
                    ),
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

// ===========================================================================
// Private sub-widgets
// ===========================================================================

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchBar({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    // The InputDecorationTheme in AppTheme already handles fill color, borders,
    // and hint style — only set values not covered by the theme.
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: TextStyle(fontSize: 15, color: tokens.textPrimary),
      decoration: InputDecoration(
        hintText: 'Search food database...',
        prefixIcon: Icon(Icons.search, color: tokens.textSecondary),
        suffixIcon: controller.text.isNotEmpty
            ? IconButton(
                icon: Icon(Icons.clear, size: 20, color: tokens.textSecondary),
                onPressed: onClear,
              )
            : null,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconBgColor;
  final Color iconColor;
  final VoidCallback onTap;

  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconBgColor,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: tokens.cardSurface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: tokens.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconBgColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                height: 1.3,
                color: tokens.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(fontSize: 12, color: tokens.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarcodeLoadingCard extends StatelessWidget {
  const _BarcodeLoadingCard();

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tokens.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tokens.border),
      ),
      child: Row(
        children: [
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 16),
          Text(
            'Looking up barcode...',
            style: TextStyle(fontSize: 14, color: tokens.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _BarcodeNotFoundCard extends StatelessWidget {
  final String barcode;
  final VoidCallback onDismiss;

  const _BarcodeNotFoundCard(
      {required this.barcode, required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    // Warning colors are semantic — kept fixed regardless of theme.
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xffFFF8E1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xffFFE082)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Color(0xffF57F17)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Product not found for barcode $barcode',
              style: const TextStyle(fontSize: 13, color: Color(0xff5D4037)),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18, color: Color(0xff5D4037)),
            onPressed: onDismiss,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}

class _BarcodeResultCard extends StatelessWidget {
  final Ingredient product;
  final String? scannedBarcode;
  final VoidCallback onDismiss;

  const _BarcodeResultCard({
    required this.product,
    required this.scannedBarcode,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;
    final barcode = product.barcode ?? scannedBarcode;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tokens.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.primary, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PRODUCT FOUND',
                      style: TextStyle(
                        fontSize: 11,
                        color: scheme.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      product.name,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: tokens.textPrimary,
                      ),
                    ),
                    if (barcode != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        'Barcode: $barcode',
                        style: TextStyle(
                            fontSize: 12, color: tokens.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
              IconButton(
                icon: Icon(Icons.close, size: 20, color: tokens.textSecondary),
                onPressed: onDismiss,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              _MacroChip(
                label: 'Protein: ${product.proteinPer100g}g / 100g',
                color: Colors.orange,
              ),
              _MacroChip(
                label: 'Carbs: ${product.carbsPer100g}g / 100g',
                color: Colors.green,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MacroChip extends StatelessWidget {
  final String label;
  final Color color;

  const _MacroChip({required this.label, required this.color});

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

class _IngredientResultTile extends StatelessWidget {
  final Ingredient ingredient;
  final VoidCallback onAdd;

  const _IngredientResultTile(
      {required this.ingredient, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.cardSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: tokens.border),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: tokens.chipBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.restaurant, size: 22, color: scheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ingredient.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: tokens.textPrimary,
                  ),
                ),
                Text(
                  '${ingredient.proteinPer100g}g protein · ${ingredient.carbsPer100g}g carbs per 100g',
                  style:
                      TextStyle(fontSize: 12, color: tokens.textSecondary),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.add_circle_outline, color: scheme.primary),
            onPressed: onAdd,
          ),
        ],
      ),
    );
  }
}

class _RecentMealTile extends StatelessWidget {
  final HomeMeal meal;
  final Color avatarColor;

  const _RecentMealTile(
      {required this.meal, required this.avatarColor});

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tokens.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tokens.border),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: avatarColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(Icons.restaurant, size: 26, color: avatarColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal.name,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: tokens.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '${meal.calories} kcal',
                  style:
                      TextStyle(fontSize: 13, color: tokens.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _MacroChip(
                label: 'P: ${meal.proteinG.round()}g',
                color: Colors.orange,
              ),
              _MacroChip(
                label: 'C: ${meal.carbsG.round()}g',
                color: Colors.green,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProgressStat extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;

  const _ProgressStat({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 12, color: tokens.textSecondary),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: highlight ? scheme.primary : tokens.textPrimary,
          ),
        ),
      ],
    );
  }
}

// ===========================================================================
// Barcode scanner full-screen page
// ===========================================================================

class _BarcodeScanPage extends StatefulWidget {
  const _BarcodeScanPage();

  @override
  State<_BarcodeScanPage> createState() => _BarcodeScanPageState();
}

class _BarcodeScanPageState extends State<_BarcodeScanPage> {
  final _controller = MobileScannerController();
  bool _scanned = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_scanned) return;
    String? barcode;
    for (final detectedBarcode in capture.barcodes) {
      final value = detectedBarcode.rawValue?.trim();
      if (value != null && value.isNotEmpty) {
        barcode = value;
        break;
      }
    }
    if (barcode != null && mounted) {
      _scanned = true;
      unawaited(_controller.stop());
      Navigator.pop(context, barcode);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    // Camera scanner is always on a black background — intentional.
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Scan Barcode'),
        actions: [
          IconButton(
            icon: const Icon(Icons.flash_on),
            onPressed: () => _controller.toggleTorch(),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(controller: _controller, onDetect: _onDetect),
          Center(
            child: Container(
              width: 260,
              height: 140,
              decoration: BoxDecoration(
                border: Border.all(color: scheme.primary, width: 3),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
          const Positioned(
            bottom: 48,
            left: 0,
            right: 0,
            child: Center(
              child: Text(
                'Point camera at a barcode',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
