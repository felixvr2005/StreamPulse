import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/theme/tokens/app_colors.dart';
import '../../../../../core/theme/tokens/app_radii.dart';
import '../../../../../core/theme/tokens/app_typography.dart';
import '../../../../theme/domain/entities/neon_accent.dart';
import '../../../../theme/presentation/providers/theme_providers.dart';

/// Selector interactivo de acentos neón personalizables inspirado en Arc Browser.
/// Permite alternar la paleta de la aplicación en 1 solo toque con micro-animaciones.
class NeonAccentSelector extends ConsumerWidget {
  final bool isCompact;

  const NeonAccentSelector({
    super.key,
    this.isCompact = false,
  });

  /// Muestra el selector modal flotante de acentos neón
  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => const _NeonAccentSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentAccent = ref.watch(themeConfigProvider).neonAccent;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(ConcentricRadii.dock),
        border: Border.all(color: AppColors.borderSubtle, width: 1.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: NeonAccent.values.map((accent) {
          final isSelected = accent == currentAccent;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: _buildAccentDot(
              accent: accent,
              isSelected: isSelected,
              onTap: () {
                ref.read(themeConfigProvider.notifier).setNeonAccent(accent);
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAccentDot({
    required NeonAccent accent,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: accent.displayName,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ConcentricRadii.pill),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          width: isSelected ? 26 : 20,
          height: isSelected ? 26 : 20,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: accent.color,
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: accent.glowColor,
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ]
                : null,
            border: Border.all(
              color: isSelected ? Colors.white : Colors.transparent,
              width: isSelected ? 2.0 : 0.0,
            ),
          ),
          child: isSelected
              ? Center(
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: accent.darkForeground,
                    ),
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

class _NeonAccentSheet extends ConsumerWidget {
  const _NeonAccentSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeConfig = ref.watch(themeConfigProvider);
    final currentAccent = themeConfig.neonAccent;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.resolveSurface3(oledPureBlack: themeConfig.oledPureBlack),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(ConcentricRadii.xl)),
        border: const Border(top: BorderSide(color: AppColors.borderSubtle, width: 1.0)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Acentos Neón (Arc Browser)', style: AppTypography.titleLarge),
          const SizedBox(height: 4),
          const Text(
            'Personaliza el tono visual primario de la aplicación con un solo toque.',
            style: AppTypography.bodyMedium,
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: NeonAccent.values.map((accent) {
              return Expanded(
                child: _buildAccentOption(
                  context: context,
                  ref: ref,
                  accent: accent,
                  isSelected: accent == currentAccent,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          // Toggle de Pantalla OLED con Negros Absolutos (#000000)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.resolveSurface2(oledPureBlack: themeConfig.oledPureBlack),
              borderRadius: BorderRadius.circular(ConcentricRadii.md),
              border: Border.all(color: AppColors.borderSubtle, width: 1.0),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          const Flexible(
                            child: Text(
                              'Negro Puro OLED (#000000)',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                            decoration: BoxDecoration(
                              color: currentAccent.color.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: currentAccent.color.withValues(alpha: 0.4),
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              'WCAG AAA',
                              style: TextStyle(
                                color: currentAccent.color,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Apaga los subpíxeles en pantallas OLED para maximizar el ahorro de batería y evitar deslumbramientos en la oscuridad.',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Switch(
                  value: themeConfig.oledPureBlack,
                  activeThumbColor: currentAccent.color,
                  activeTrackColor: currentAccent.color.withValues(alpha: 0.35),
                  inactiveThumbColor: AppColors.textSecondary,
                  inactiveTrackColor: Colors.white12,
                  onChanged: (enabled) {
                    ref.read(themeConfigProvider.notifier).setOledPureBlack(enabled);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccentOption({
    required BuildContext context,
    required WidgetRef ref,
    required NeonAccent accent,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: () {
        ref.read(themeConfigProvider.notifier).setNeonAccent(accent);
        Navigator.of(context).pop();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: accent.color.withValues(alpha: isSelected ? 0.25 : 0.10),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? accent.color : AppColors.borderSubtle,
                  width: isSelected ? 2.5 : 1.0,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: accent.glowColor,
                          blurRadius: 14,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: Center(
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent.color,
                  ),
                  child: isSelected
                      ? Icon(Icons.check, size: 14, color: accent.darkForeground)
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              accent.displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: AppTypography.bodySmall.copyWith(
                color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
