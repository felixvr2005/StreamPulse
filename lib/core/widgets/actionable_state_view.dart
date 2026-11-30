import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Vista reutilizable de estados vacíos y de error accionables con diseño OLED puro.
class ActionableStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? message;
  final String primaryActionLabel;
  final VoidCallback onPrimaryAction;
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;
  final Color? iconColor;
  final String? errorCode;
  final EdgeInsetsGeometry padding;
  final Widget? trailing;

  const ActionableStateView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    required this.primaryActionLabel,
    required this.onPrimaryAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
    this.iconColor,
    this.errorCode,
    this.padding = const EdgeInsets.all(24.0),
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildIcon(),
            const SizedBox(height: 16),
            _buildTitle(),
            if (errorCode != null && errorCode!.isNotEmpty) ...[
              const SizedBox(height: 6),
              _buildErrorCodeBadge(),
            ],
            if (message != null && message!.isNotEmpty) ...[
              const SizedBox(height: 8),
              _buildMessage(),
            ],
            const SizedBox(height: 20),
            _buildActionButtons(),
            if (trailing != null) ...[
              const SizedBox(height: 12),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildIcon() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (iconColor ?? AppTheme.primary).withValues(alpha: 0.12),
        shape: BoxShape.circle,
        border: Border.all(
          color: (iconColor ?? AppTheme.primary).withValues(alpha: 0.25),
        ),
      ),
      child: Icon(
        icon,
        color: iconColor ?? AppTheme.primary,
        size: 42,
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      title,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.bold,
        letterSpacing: -0.2,
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildErrorCodeBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.white12),
      ),
      child: Text(
        errorCode!,
        style: const TextStyle(
          color: Colors.white60,
          fontSize: 11,
          fontFamily: 'monospace',
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildMessage() {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 480),
      child: Text(
        message!,
        style: const TextStyle(
          color: Colors.white60,
          fontSize: 13,
          height: 1.4,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildActionButtons() {
    return Wrap(
      spacing: 12,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            elevation: 0,
          ),
          onPressed: onPrimaryAction,
          child: Text(
            primaryActionLabel,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
        ),
        if (secondaryActionLabel != null && onSecondaryAction != null)
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white70,
              side: const BorderSide(color: Colors.white24),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: onSecondaryAction,
            child: Text(
              secondaryActionLabel!,
              style: const TextStyle(fontSize: 13),
            ),
          ),
      ],
    );
  }
}
