import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/dazn_category.dart';
import '../providers/dazn_hub_notifier.dart';

class DaznFilterChipsBar extends ConsumerWidget {
  const DaznFilterChipsBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = ref.watch(
      daznHubNotifierProvider.select((s) => s.selectedCategory),
    );
    final onlyLive = ref.watch(
      daznHubNotifierProvider.select((s) => s.onlyLive),
    );
    final notifier = ref.read(daznHubNotifierProvider.notifier);

    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          // Live toggle chip
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              avatar: Icon(
                Icons.circle,
                size: 8,
                color: onlyLive ? Colors.white : const Color(0xFFFF2A2A),
              ),
              label: const Text('En Vivo'),
              selected: onlyLive,
              onSelected: (val) => notifier.toggleOnlyLive(val),
              backgroundColor: const Color(0xFF1A1A1A),
              selectedColor: const Color(0xFFFF1E1E),
              labelStyle: TextStyle(
                color: onlyLive ? Colors.white : Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
              side: BorderSide(
                color: onlyLive
                    ? const Color(0xFFFF1E1E)
                    : Colors.white.withValues(alpha: 0.1),
                width: 1,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              showCheckmark: false,
            ),
          ),
          // Category chips
          ...DaznCategory.values.map((category) {
            final isSelected = selectedCategory == category;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(category.displayName),
                selected: isSelected,
                onSelected: (_) => notifier.setCategory(category),
                backgroundColor: const Color(0xFF1A1A1A),
                selectedColor: const Color(0xFFF5E400),
                labelStyle: TextStyle(
                  color: isSelected ? Colors.black : Colors.white70,
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                ),
                side: BorderSide(
                  color: isSelected
                      ? const Color(0xFFF5E400)
                      : Colors.white.withValues(alpha: 0.08),
                  width: 1,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                showCheckmark: false,
              ),
            );
          }),
        ],
      ),
    );
  }
}
