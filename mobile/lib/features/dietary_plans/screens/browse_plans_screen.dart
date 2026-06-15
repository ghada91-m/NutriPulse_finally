import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../models/dietary_plan_model.dart';
import '../services/dietary_plan_service.dart';
import 'plan_detail_screen.dart';

class BrowsePlansScreen extends StatefulWidget {
  const BrowsePlansScreen({super.key});

  @override
  State<BrowsePlansScreen> createState() => _BrowsePlansScreenState();
}

class _BrowsePlansScreenState extends State<BrowsePlansScreen> {
  final _service = DietaryPlanService();

  List<DietaryPlanSummary> _plans = [];
  int? _currentPlanId;
  bool _loading = true;
  String? _error;
  String _filter = 'All';

  static const _filters = ['All', 'WeightLoss', 'Maintenance', 'WeightGain'];
  static const _filterLabels = ['All', 'Weight Loss', 'Maintenance', 'Weight Gain'];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final results = await Future.wait([
        _service.getAllPlans(),
        _service.getMyPlan().then<int?>((p) => p.planId).catchError((_) => null),
      ]);
      if (mounted) {
        setState(() {
          _plans = results[0] as List<DietaryPlanSummary>;
          _currentPlanId = results[1] as int?;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceFirst('Exception: ', '');
          _loading = false;
        });
      }
    }
  }

  List<DietaryPlanSummary> get _filtered =>
      _filter == 'All' ? _plans : _plans.where((p) => p.goal == _filter).toList();

  Future<void> _select(DietaryPlanSummary plan) async {
    final scheme = Theme.of(context).colorScheme;
    try {
      await _service.selectPlan(plan.id);
      if (!mounted) return;
      setState(() => _currentPlanId = plan.id);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("'${plan.name}' is now your active plan."),
          backgroundColor: scheme.primary,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: 200,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  scheme.primary.withValues(alpha: 0.10),
                  tokens.background,
                ],
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(tokens, scheme),
                _buildFilterRow(tokens, scheme),
                const SizedBox(height: 8),
                Expanded(child: _buildBody(tokens, scheme)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(AppColorTokens tokens, ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Row(
        children: [
          if (Navigator.canPop(context))
            IconButton(
              icon: Icon(Icons.arrow_back, color: scheme.primary),
              onPressed: () => Navigator.pop(context),
            ),
          Text(
            'Browse Plans',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: tokens.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterRow(AppColorTokens tokens, ColorScheme scheme) {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _filters.length,
        separatorBuilder: (_, index) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final active = _filter == _filters[i];
          return GestureDetector(
            onTap: () => setState(() => _filter = _filters[i]),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: active ? scheme.primary : tokens.cardSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: active ? scheme.primary : tokens.border,
                ),
              ),
              child: Text(
                _filterLabels[i],
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: active ? Colors.white : tokens.textSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(AppColorTokens tokens, ColorScheme scheme) {
    if (_loading) {
      return Center(child: CircularProgressIndicator(color: scheme.primary));
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48, color: tokens.textSecondary),
            const SizedBox(height: 12),
            Text(_error!, style: TextStyle(color: tokens.textSecondary)),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _load, child: const Text('Retry')),
          ],
        ),
      );
    }
    final visible = _filtered;
    if (visible.isEmpty) {
      return Center(
        child: Text(
          'No plans for this goal.',
          style: TextStyle(color: tokens.textSecondary),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: visible.length,
      itemBuilder: (_, i) => _PlanCard(
        plan: visible[i],
        isCurrent: visible[i].id == _currentPlanId,
        onViewDetails: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => PlanDetailScreen(planId: visible[i].id)),
        ).then((_) => _load()),
        onSelect: () => _select(visible[i]),
      ),
    );
  }
}

// ── Plan Card ─────────────────────────────────────────────────────────────────

class _PlanCard extends StatefulWidget {
  final DietaryPlanSummary plan;
  final bool isCurrent;
  final VoidCallback onViewDetails;
  final VoidCallback onSelect;

  const _PlanCard({
    required this.plan,
    required this.isCurrent,
    required this.onViewDetails,
    required this.onSelect,
  });

  @override
  State<_PlanCard> createState() => _PlanCardState();
}

class _PlanCardState extends State<_PlanCard> {
  bool _selecting = false;

  Color get _goalColor {
    switch (widget.plan.goal) {
      case 'WeightLoss': return Colors.orange;
      case 'WeightGain': return Colors.green;
      default: return Colors.blue;
    }
  }

  String get _goalLabel {
    switch (widget.plan.goal) {
      case 'WeightLoss': return 'Weight Loss';
      case 'WeightGain': return 'Weight Gain';
      default: return 'Maintenance';
    }
  }

  Future<void> _handleSelect() async {
    setState(() => _selecting = true);
    widget.onSelect();
    await Future.delayed(const Duration(milliseconds: 500));
    if (mounted) setState(() => _selecting = false);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: tokens.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: widget.isCurrent
            ? Border.all(color: scheme.primary, width: 2)
            : Border.all(color: tokens.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.plan.name,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: tokens.textPrimary,
                    ),
                  ),
                ),
                if (widget.isCurrent)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: tokens.chipBackground,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Current',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: scheme.primary,
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _goalColor.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      _goalLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: _goalColor,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              widget.plan.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: tokens.textSecondary),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.local_fire_department_outlined,
                    size: 14, color: scheme.primary),
                const SizedBox(width: 4),
                Text(
                  '${widget.plan.caloriesMin}–${widget.plan.caloriesMax} kcal',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: tokens.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: widget.onViewDetails,
                    child: const Text('View Details'),
                  ),
                ),
                if (!widget.isCurrent) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _selecting ? null : _handleSelect,
                      child: _selecting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Select'),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
