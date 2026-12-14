import 'package:flutter/material.dart';
import '../../core/constants/categories.dart';
import '../../core/utils/warranty_utils.dart';

/// Uses the user's selected theme accent for active/upcoming warranties and
/// restrained semantic tones only for expiring/expired states.
Color warrantyStatusColor(WarrantyStatus status, {Color? accent}) => switch (status) {
      WarrantyStatus.active => accent ?? const Color(0xFFD4FF2A),
      WarrantyStatus.expiringSoon => const Color(0xFFF5A623),
      WarrantyStatus.expired => const Color(0xFFFF5A52),
      WarrantyStatus.upcoming => accent ?? const Color(0xFF0A84FF),
      WarrantyStatus.suspended => const Color(0xFF8E8E93),
      WarrantyStatus.disputed => const Color(0xFF8E8E93),
      WarrantyStatus.none => const Color(0xFF8E8E93),
    };

class StatusBadge extends StatelessWidget {
  final WarrantyStatus status;
  final String? customLabel;

  const StatusBadge({super.key, required this.status, this.customLabel});

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final color = warrantyStatusColor(status, accent: accent);
    final label = switch (status) {
      WarrantyStatus.active => 'Active',
      WarrantyStatus.expiringSoon => 'Expiring',
      WarrantyStatus.expired => 'Expired',
      WarrantyStatus.upcoming => 'Upcoming',
      WarrantyStatus.suspended => 'Suspended',
      WarrantyStatus.disputed => 'Disputed',
      WarrantyStatus.none => 'No Warranty',
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5.5,
            height: 5.5,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
          const SizedBox(width: 6),
          Text(
            customLabel ?? label,
            style: TextStyle(
              color: color,
              fontSize: 11.5,
              fontWeight: FontWeight.w400,
              letterSpacing: -0.1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Classic smooth pill progress timeline bar with a gently decreased tip gleam.
class WarrantyTimelineBar extends StatelessWidget {
  final DateTime startDate;
  final DateTime endDate;
  final WarrantyStatus status;
  final bool showDates;

  const WarrantyTimelineBar({
    super.key,
    required this.startDate,
    required this.endDate,
    required this.status,
    this.showDates = true,
  });

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final color = warrantyStatusColor(status, accent: accent);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final progress = WarrantyUtils.warrantyProgress(
      startDate: startDate,
      endDate: endDate,
    ).clamp(0.06, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: progress),
          duration: const Duration(milliseconds: 520),
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            return SizedBox(
              height: 14,
              width: double.infinity,
              child: CustomPaint(
                painter: _GlowingTimelinePainter(
                  progress: value,
                  accentColor: color,
                  isDark: isDark,
                ),
              ),
            );
          },
        ),
        if (showDates) ...[
          const SizedBox(height: 3),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                WarrantyUtils.formatDate(startDate),
                style: TextStyle(fontSize: 11, color: muted),
              ),
              Text(
                'Ends ${WarrantyUtils.formatDate(endDate)}',
                style: TextStyle(fontSize: 11, color: muted, fontWeight: FontWeight.w400),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _GlowingTimelinePainter extends CustomPainter {
  final double progress;
  final Color accentColor;
  final bool isDark;

  const _GlowingTimelinePainter({
    required this.progress,
    required this.accentColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const barHeight = 5.5;
    final centerY = size.height / 2;
    final top = centerY - barHeight / 2;
    const radius = Radius.circular(barHeight / 2);

    // 1. Clean recessed track
    final trackRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, top, size.width, barHeight),
      radius,
    );
    final trackPaint = Paint()
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.11)
          : Colors.black.withValues(alpha: 0.08)
      ..isAntiAlias = true;
    canvas.drawRRect(trackRect, trackPaint);

    final fillWidth = (size.width * progress).clamp(barHeight, size.width);
    final tipX = fillWidth;

    // 2. Very subtle, decreased tip gleam
    if (isDark) {
      final outerGlowRect = Rect.fromCenter(
        center: Offset((tipX - 5).clamp(0, size.width), centerY),
        width: 24,
        height: 10,
      );
      final outerGlowPaint = Paint()
        ..color = Color.lerp(accentColor, Colors.white, 0.4)!.withValues(alpha: 0.11)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0)
        ..isAntiAlias = true;
      canvas.drawOval(outerGlowRect, outerGlowPaint);

      final innerGlowRect = Rect.fromCenter(
        center: Offset((tipX - 2).clamp(0, size.width), centerY),
        width: 11,
        height: 6.5,
      );
      final innerGlowPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.16)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.5)
        ..isAntiAlias = true;
      canvas.drawOval(innerGlowRect, innerGlowPaint);
    }

    // 3. Smooth filled progress pill with soft luminous tip
    final fillRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, top, fillWidth, barHeight),
      radius,
    );
    final baseStart = isDark
        ? Color.lerp(accentColor, const Color(0xFFE5E5EA), 0.35)!.withValues(alpha: 0.85)
        : accentColor.withValues(alpha: 0.82);
    final baseMid = isDark
        ? Color.lerp(accentColor, Colors.white, 0.38)!
        : accentColor;
    final tipBright = isDark
        ? Color.lerp(accentColor, Colors.white, 0.72)!
        : Color.lerp(accentColor, Colors.white, 0.22)!;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        stops: const [0.0, 0.78, 1.0],
        colors: [baseStart, baseMid, tipBright],
      ).createShader(Rect.fromLTWH(0, top, fillWidth, barHeight))
      ..isAntiAlias = true;

    canvas.drawRRect(fillRect, fillPaint);
  }

  @override
  bool shouldRepaint(covariant _GlowingTimelinePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.isDark != isDark;
}
