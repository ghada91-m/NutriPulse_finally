import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';

class HydrationCard extends StatefulWidget {
  final int initialCups;
  final void Function(int cups) onCupsSaved;

  const HydrationCard({
    super.key,
    required this.initialCups,
    required this.onCupsSaved,
  });

  @override
  State<HydrationCard> createState() => _HydrationCardState();
}

class _HydrationCardState extends State<HydrationCard> {
  late int cups;

  final int targetCups = 8;

  double get liters => cups * 0.3125;

  @override
  void initState() {
    super.initState();
    cups = widget.initialCups.clamp(0, targetCups);
  }

  @override
  void didUpdateWidget(HydrationCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialCups != widget.initialCups) {
      cups = widget.initialCups.clamp(0, targetCups);
    }
  }

  void addCup() {
    if (cups < targetCups) {
      setState(() => cups++);
      widget.onCupsSaved(cups);
    }
  }

  void removeCup() {
    if (cups > 0) {
      setState(() => cups--);
      widget.onCupsSaved(cups);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.appColors;
    final scheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: tokens.chipBackground,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// HEADER
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Hydration",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "Daily water target",
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: tokens.cardSurface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "${liters.toStringAsFixed(1)} L",
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                    color: scheme.primary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          /// WATER CUPS
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(targetCups, (index) {
                      final filled = index < cups;
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: filled
                                ? scheme.primary
                                : tokens.cardSurface,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.local_drink,
                            color: filled ? Colors.white : Colors.grey,
                            size: 22,
                          ),
                        ),
                      );
                    }),
                  ),
                ),
              ),

              const SizedBox(width: 12),

              /// REMOVE BUTTON
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: removeCup,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: tokens.cardSurface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(Icons.remove, color: scheme.primary),
                ),
              ),

              const SizedBox(width: 10),

              /// ADD BUTTON
              InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: addCup,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: scheme.primary,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.add, color: Colors.white),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          /// PROGRESS
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: cups / targetCups,
              minHeight: 9,
              color: scheme.primary,
              backgroundColor: tokens.cardSurface,
            ),
          ),
        ],
      ),
    );
  }
}
