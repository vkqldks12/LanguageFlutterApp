import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';

class WritingToolbar extends StatelessWidget {
  final VoidCallback onClear;
  final VoidCallback onUndo;
  final VoidCallback onToggleGuide;
  final VoidCallback onConfirm;
  final bool isGuideVisible;
  final bool hasStrokes;

  const WritingToolbar({
    super.key,
    required this.onClear,
    required this.onUndo,
    required this.onToggleGuide,
    required this.onConfirm,
    required this.isGuideVisible,
    required this.hasStrokes,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _ToolButton(
            icon: Icons.visibility_rounded,
            activeIcon: Icons.visibility_off_rounded,
            label: '가이드',
            isActive: isGuideVisible,
            color: AppColors.strokeActive,
            onTap: onToggleGuide,
          ),
          const SizedBox(width: 12),
          _ToolButton(
            icon: Icons.undo_rounded,
            label: '되돌리기',
            color: AppColors.textMedium,
            enabled: hasStrokes,
            onTap: onUndo,
          ),
          const SizedBox(width: 12),
          _ToolButton(
            icon: Icons.delete_outline_rounded,
            label: '지우기',
            color: AppColors.primary,
            enabled: hasStrokes,
            onTap: onClear,
          ),
          const SizedBox(width: 12),
          _ConfirmButton(
            enabled: hasStrokes,
            onTap: onConfirm,
          ),
        ],
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  final IconData icon;
  final IconData? activeIcon;
  final String label;
  final Color color;
  final bool isActive;
  final bool enabled;
  final VoidCallback onTap;

  const _ToolButton({
    required this.icon,
    this.activeIcon,
    required this.label,
    required this.color,
    this.isActive = false,
    this.enabled = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final opacity = enabled ? 1.0 : 0.3;
    return Opacity(
      opacity: opacity,
      child: GestureDetector(
        onTap: enabled
            ? () {
                HapticFeedback.lightImpact();
                onTap();
              }
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: isActive
                    ? color.withValues(alpha: 0.15)
                    : AppColors.bgWhite,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isActive
                      ? color
                      : AppColors.strokeGuide,
                  width: 1.5,
                ),
              ),
              child: Icon(
                isActive ? (activeIcon ?? icon) : icon,
                color: isActive ? color : AppColors.textMedium,
                size: 24,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConfirmButton extends StatelessWidget {
  final bool enabled;
  final VoidCallback onTap;

  const _ConfirmButton({
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.3,
      child: GestureDetector(
        onTap: enabled
            ? () {
                HapticFeedback.mediumImpact();
                onTap();
              }
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.secondary,
                    AppColors.secondary.withValues(alpha: 0.8),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: enabled
                    ? [
                        BoxShadow(
                          color:
                              AppColors.secondary.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: AppColors.bgWhite,
                size: 28,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '확인',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColors.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
