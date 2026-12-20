import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class ChipiLogoBadge extends StatelessWidget {
  final double size;

  const ChipiLogoBadge({super.key, this.size = 64});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [ChipiColors.pinkSoft, ChipiColors.butterYellow],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.32),
        border: Border.all(
          color: ChipiColors.pinkPrimary.withValues(alpha: 0.35),
        ),
      ),
      child: Icon(
        Icons.cake_rounded,
        size: size * 0.52,
        color: ChipiColors.pinkPrimary,
      ),
    );
  }
}

class ChipiPillTag extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Color textColor;

  const ChipiPillTag({
    super.key,
    required this.label,
    required this.bgColor,
    this.textColor = ChipiColors.chocoText,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class ChipiStateBox extends StatelessWidget {
  final IconData? icon;
  final String title;
  final String message;
  final Color accentColor;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool isLoading;

  const ChipiStateBox({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.accentColor = ChipiColors.pinkPrimary,
    this.actionLabel,
    this.onAction,
  }) : isLoading = false;

  const ChipiStateBox.loading({
    super.key,
    this.title = 'Memuat data...',
    this.message = 'Mohon tunggu sebentar.',
    this.accentColor = ChipiColors.pinkPrimary,
  }) : icon = null,
       actionLabel = null,
       onAction = null,
       isLoading = true;

  const ChipiStateBox.empty({
    super.key,
    this.icon = Icons.inbox_outlined,
    required this.title,
    required this.message,
    this.accentColor = ChipiColors.pinkPrimary,
    this.actionLabel,
    this.onAction,
  }) : isLoading = false;

  const ChipiStateBox.error({
    super.key,
    this.icon = Icons.error_outline_rounded,
    this.title = 'Terjadi kesalahan',
    required this.message,
    this.accentColor = Colors.redAccent,
    this.actionLabel = 'Coba Lagi',
    this.onAction,
  }) : isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: isLoading
                  ? SizedBox(
                      width: 32,
                      height: 32,
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: accentColor,
                      ),
                    )
                  : Icon(
                      icon ?? Icons.info_outline_rounded,
                      size: 36,
                      color: accentColor,
                    ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: ChipiColors.chocoText,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: ChipiColors.mutedText,
              ),
            ),
            if (!isLoading && actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              ElevatedButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}
