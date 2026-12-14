import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/categories.dart';
import '../../core/theme/app_theme.dart';

/// Snappy iOS spring press animation with subtle haptic feedback.
class IosBouncyTap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool haptic;

  const IosBouncyTap({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.94,
    this.haptic = true,
  });

  @override
  State<IosBouncyTap> createState() => _IosBouncyTapState();
}

class _IosBouncyTapState extends State<IosBouncyTap> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => _setPressed(true),
      onTapUp: widget.onTap == null
          ? null
          : (_) {
              _setPressed(false);
              if (widget.haptic) HapticFeedback.lightImpact();
              widget.onTap?.call();
            },
      onTapCancel: () => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: Duration(milliseconds: _pressed ? 95 : 260),
        curve: _pressed ? Curves.easeOutCubic : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

/// Circular iOS 27 Liquid Glass icon button (top bar actions & back button).
class IosGlassCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final Color? iconColor;
  final double size;
  final double iconSize;
  final String? tooltip;

  const IosGlassCircleButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.iconColor,
    this.size = 42,
    this.iconSize = 20,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final button = IosBouncyTap(
      onTap: onTap,
      pressedScale: 0.86,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.40 : 0.08),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipOval(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16, tileMode: TileMode.mirror),
            child: CustomPaint(
              foregroundPainter: _LiquidCircleEdgePainter(isDark: isDark),
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isDark
                      ? const Color(0xFF141416).withValues(alpha: 0.88)
                      : Colors.white.withValues(alpha: 0.90),
                ),
                child: Icon(
                  icon,
                  size: iconSize,
                  color: iconColor ?? (isDark ? Colors.white : Colors.black),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}

class _LiquidCircleEdgePainter extends CustomPainter {
  final bool isDark;

  const _LiquidCircleEdgePainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 0.75;
    final rect = Rect.fromCircle(center: center, radius: radius);

    // Clean, subtle edge-only highlight matching reference (zero inner gradient)
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..isAntiAlias = true
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: const [0.0, 0.45, 0.82, 1.0],
        colors: isDark
            ? [
                Colors.white.withValues(alpha: 0.28),
                Colors.white.withValues(alpha: 0.11),
                Colors.white.withValues(alpha: 0.07),
                Colors.white.withValues(alpha: 0.16),
              ]
            : [
                Colors.black.withValues(alpha: 0.08),
                Colors.black.withValues(alpha: 0.05),
                Colors.black.withValues(alpha: 0.06),
                Colors.black.withValues(alpha: 0.10),
              ],
      ).createShader(rect);
    canvas.drawCircle(center, radius, rimPaint);
  }

  @override
  bool shouldRepaint(covariant _LiquidCircleEdgePainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

/// Authentic iOS inset grouped container (#161618 dark / #FFFFFF light).
class IosGroupedCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final Color? color;

  const IosGroupedCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius = 20,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? (isDark ? AppTheme.darkCard : AppTheme.lightCard),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.075)
              : Colors.black.withValues(alpha: 0.05),
          width: 0.8,
        ),
      ),
      child: child,
    );
  }
}

/// iOS rounded-square colored icon tile (30x30, radius 8) used in Settings & Overview.
class IosIconBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color iconColor;
  final double size;
  final double iconSize;
  final bool circle;

  const IosIconBadge({
    super.key,
    required this.icon,
    required this.color,
    this.iconColor = Colors.white,
    this.size = 34,
    this.iconSize = 17,
    this.circle = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(size * 0.27),
      ),
      child: Icon(icon, size: iconSize, color: iconColor),
    );
  }
}

/// Smooth sliding iOS pill segmented control (e.g. System | Light | Dark, All | Active | Expiring).
class IosSegmentedControl<T> extends StatelessWidget {
  final List<(T value, String label)> items;
  final T selected;
  final ValueChanged<T> onChanged;

  const IosSegmentedControl({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final selectedIndex = items.indexWhere((e) => e.$1 == selected).clamp(0, items.length - 1);

    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth - 6) / items.length;
        return Container(
          height: 38,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF242426)
                : const Color(0xFFE5E5EA),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                left: selectedIndex * itemWidth,
                top: 0,
                bottom: 0,
                width: itemWidth,
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF636366)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.1),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: items.map((entry) {
                  final active = entry.$1 == selected;
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onChanged(entry.$1);
                      },
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: active ? FontWeight.w500 : FontWeight.w400,
                            color: active
                                ? (isDark ? Colors.white : Colors.black)
                                : (isDark ? Colors.white70 : Colors.black54),
                          ),
                          child: Text(entry.$2, maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// iOS Large Title header with uppercase eyebrow and optional top-right glass buttons.
class IosLargeTitleHeader extends StatelessWidget {
  final String? eyebrow;
  final String title;
  final List<Widget> actions;
  final Widget? leading;

  const IosLargeTitleHeader({
    super.key,
    this.eyebrow,
    required this.title,
    this.actions = const [],
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (leading != null || actions.isNotEmpty)
          Row(
            children: [
              if (leading != null) leading!,
              const Spacer(),
              ...actions.map(
                (a) => Padding(padding: const EdgeInsets.only(left: 10), child: a),
              ),
            ],
          ),
        if (leading != null || actions.isNotEmpty) const SizedBox(height: 12),
        if (eyebrow != null) ...[
          Text(
            eyebrow!.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              letterSpacing: 0.7,
              color: muted,
            ),
          ),
          const SizedBox(height: 3),
        ],
        Text(
          title,
          style: const TextStyle(
            fontSize: 34,
            fontWeight: FontWeight.w400,
            letterSpacing: -0.5,
            height: 1.08,
          ),
        ),
      ],
    );
  }
}

/// Centered iOS empty state matching the reference screenshots (tinted halo + bold title + pill CTA).
/// Circular iOS Liquid Glass shield badge with luminous directional edge glow.
class LiquidGlassShieldIcon extends StatelessWidget {
  final double size;
  final double iconSize;
  final Color? accentColor;

  const LiquidGlassShieldIcon({
    super.key,
    this.size = 78,
    this.iconSize = 36,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final accent = accentColor ?? Theme.of(context).colorScheme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: isDark ? 0.28 : 0.18),
            blurRadius: 20,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: CustomPaint(
            painter: _LiquidGlassShieldRimPainter(accent: accent, isDark: isDark),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-0.25, -0.3),
                  radius: 0.95,
                  colors: [
                    accent.withValues(alpha: isDark ? 0.26 : 0.20),
                    accent.withValues(alpha: isDark ? 0.10 : 0.08),
                  ],
                ),
              ),
              alignment: Alignment.center,
              child: Icon(
                CupertinoIcons.checkmark_shield_fill,
                size: iconSize,
                color: accent,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LiquidGlassShieldRimPainter extends CustomPainter {
  final Color accent;
  final bool isDark;

  const _LiquidGlassShieldRimPainter({required this.accent, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 1.0;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..isAntiAlias = true
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(accent, Colors.white, isDark ? 0.35 : 0.5)!.withValues(alpha: isDark ? 0.65 : 0.75),
          accent.withValues(alpha: isDark ? 0.22 : 0.18),
          accent.withValues(alpha: isDark ? 0.45 : 0.35),
        ],
      ).createShader(rect);
    canvas.drawCircle(center, radius, rimPaint);

    final innerGlow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..color = accent.withValues(alpha: isDark ? 0.18 : 0.10)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.8)
      ..isAntiAlias = true;
    canvas.drawCircle(center, radius - 1.5, innerGlow);
  }

  @override
  bool shouldRepaint(covariant _LiquidGlassShieldRimPainter oldDelegate) =>
      oldDelegate.accent != accent || oldDelegate.isDark != isDark;
}

class IosEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color? accentColor;
  final Widget? customBadge;

  const IosEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
    this.accentColor,
    this.customBadge,
  });

  @override
  Widget build(BuildContext context) {
    final accent = accentColor ?? Theme.of(context).colorScheme.primary;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 34),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          customBadge ??
              Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accent.withValues(alpha: 0.16),
                ),
                child: Icon(icon, size: 34, color: accent),
              ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w400,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14.5, color: muted, height: 1.38),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 20),
            IosBouncyTap(
              onTap: onAction,
              child: FilledButton(
                onPressed: onAction,
                child: Text(actionLabel!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Floating circular '+' Liquid Glass accent button placed above the right edge of the dock.
class IosFloatingAddButton extends StatelessWidget {
  final VoidCallback onTap;
  final Color accentColor;
  final Color iconColor;

  const IosFloatingAddButton({
    super.key,
    required this.onTap,
    required this.accentColor,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return IosBouncyTap(
      onTap: onTap,
      pressedScale: 0.88,
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  accentColor.withValues(alpha: 0.82),
                  accentColor.withValues(alpha: 0.62),
                ],
              ),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.28),
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.28),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(CupertinoIcons.add, size: 26, color: iconColor),
          ),
        ),
      ),
    );
  }
}

/// Minimal geometric iOS Home icon (rounded pitched roof, no overhang, rounded doorway cutout).
class IosHomeIcon extends StatelessWidget {
  final double size;
  final Color color;
  final bool filled;

  const IosHomeIcon({
    super.key,
    this.size = 22,
    required this.color,
    this.filled = true,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _IosHomeIconPainter(color: color, filled: filled),
    );
  }
}

class _IosHomeIconPainter extends CustomPainter {
  final Color color;
  final bool filled;

  const _IosHomeIconPainter({required this.color, required this.filled});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      // Peak (slightly rounded)
      ..moveTo(w * 0.455, h * 0.145)
      ..quadraticBezierTo(w * 0.50, h * 0.105, w * 0.545, h * 0.145)
      // Right roof slope to right shoulder
      ..lineTo(w * 0.855, h * 0.395)
      ..quadraticBezierTo(w * 0.885, h * 0.42, w * 0.885, h * 0.46)
      // Right wall down to bottom-right corner
      ..lineTo(w * 0.885, h * 0.80)
      ..quadraticBezierTo(w * 0.885, h * 0.88, w * 0.805, h * 0.88)
      // Bottom right segment to doorway right edge
      ..lineTo(w * 0.655, h * 0.88)
      ..quadraticBezierTo(w * 0.615, h * 0.88, w * 0.615, h * 0.84)
      // Doorway right wall up to rounded top
      ..lineTo(w * 0.615, h * 0.635)
      ..quadraticBezierTo(w * 0.615, h * 0.575, w * 0.555, h * 0.575)
      ..lineTo(w * 0.445, h * 0.575)
      ..quadraticBezierTo(w * 0.385, h * 0.575, w * 0.385, h * 0.635)
      // Doorway left wall down
      ..lineTo(w * 0.385, h * 0.84)
      ..quadraticBezierTo(w * 0.385, h * 0.88, w * 0.345, h * 0.88)
      // Bottom left corner
      ..lineTo(w * 0.195, h * 0.88)
      ..quadraticBezierTo(w * 0.115, h * 0.88, w * 0.115, h * 0.80)
      // Left wall up to left shoulder
      ..lineTo(w * 0.115, h * 0.46)
      ..quadraticBezierTo(w * 0.115, h * 0.42, w * 0.145, h * 0.395)
      ..close();

    final paint = Paint()
      ..color = color
      ..isAntiAlias = true
      ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = w * 0.085
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _IosHomeIconPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.filled != filled;
}

class LiquidDockItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final Widget Function(bool active, Color color, double size)? iconBuilder;

  const LiquidDockItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.iconBuilder,
  });
}

/// Authentic iOS 27 Liquid Glass Floating Pill Dock with:
/// - Real-time horizontal finger-drag gliding across tabs
/// - Expanding frosted refraction glass lens with accent glow under the active tab
/// - Spring-back settle animation & haptic tick on tab switches
class IosLiquidGlassDock extends StatefulWidget {
  final List<LiquidDockItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final Color accentColor;

  const IosLiquidGlassDock({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onSelect,
    required this.accentColor,
  });

  @override
  State<IosLiquidGlassDock> createState() => _IosLiquidGlassDockState();
}

class _IosLiquidGlassDockState extends State<IosLiquidGlassDock> {
  bool _isDragging = false;
  double? _dragFraction; // 0.0 .. (items.length - 1)
  int _lastHapticIndex = -1;

  void _updateDrag(double localX, double totalWidth) {
    final count = widget.items.length;
    final slotWidth = totalWidth / count;
    final raw = ((localX - slotWidth / 2) / slotWidth).clamp(0.0, (count - 1).toDouble());
    final hovered = raw.round().clamp(0, count - 1);
    if (hovered != _lastHapticIndex) {
      _lastHapticIndex = hovered;
      HapticFeedback.selectionClick();
    }
    setState(() {
      _isDragging = true;
      _dragFraction = raw;
    });
  }

  void _finishDrag() {
    if (_dragFraction != null) {
      final target = _dragFraction!.round().clamp(0, widget.items.length - 1);
      if (target != widget.currentIndex) {
        HapticFeedback.lightImpact();
        widget.onSelect(target);
      }
    }
    setState(() {
      _isDragging = false;
      _dragFraction = null;
      _lastHapticIndex = -1;
    });
  }

  /// 4x5 color matrix boosting backdrop vibrancy/saturation (1.45x) so colors
  /// scrolling behind the glass glow like real iOS Liquid Glass instead of turning muddy grey.
  static const List<double> _darkVibrancyMatrix = <double>[
    1.3543, -0.3218, -0.0325, 0, 0,
    -0.0957, 1.1282, -0.0325, 0, 0,
    -0.0957, -0.3218, 1.4175, 0, 0,
    0, 0, 0, 1, 0,
  ];

  static const List<double> _lightVibrancyMatrix = <double>[
    1.2756, -0.2503, -0.0253, 0, 10,
    -0.0744, 1.0997, -0.0253, 0, 10,
    -0.0744, -0.2503, 1.3247, 0, 10,
    0, 0, 0, 1, 0,
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final count = widget.items.length;
    final activeFraction = _dragFraction ?? widget.currentIndex.toDouble();
    final highlightedIndex = activeFraction.round().clamp(0, count - 1);

    final glassFilter = ImageFilter.compose(
      outer: ColorFilter.matrix(
        isDark ? _darkVibrancyMatrix : _lightVibrancyMatrix,
      ),
      inner: ImageFilter.blur(
        sigmaX: 16,
        sigmaY: 16,
        tileMode: TileMode.mirror,
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        const innerPadding = 6.0;
        final trackWidth = constraints.maxWidth - innerPadding * 2;
        final slotWidth = trackWidth / count;
        final lensWidth = slotWidth + (_isDragging ? 8 : 2);
        final lensLeft = (innerPadding + activeFraction * slotWidth - (_isDragging ? 4 : 1))
            .clamp(4.0, constraints.maxWidth - lensWidth - 4.0);

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: (d) => _updateDrag(d.localPosition.dx - innerPadding, trackWidth),
          onHorizontalDragUpdate: (d) => _updateDrag(d.localPosition.dx - innerPadding, trackWidth),
          onHorizontalDragEnd: (_) => _finishDrag(),
          onHorizontalDragCancel: _finishDrag,
          child: SizedBox(
            height: 68,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(36),
              // IMPORTANT: No BoxShadow behind ClipRRect — otherwise BackdropFilter
              // blurs the dark shadow instead of the bright elements behind the navbar.
              child: BackdropFilter(
                filter: glassFilter,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(36),
                    // Clean stealth glass tint over black, while letting bright backdrops shine through
                    color: isDark
                        ? const Color(0xFF141416).withValues(alpha: 0.38)
                        : Colors.white.withValues(alpha: 0.38),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.12)
                          : Colors.black.withValues(alpha: 0.08),
                      width: 0.85,
                    ),
                  ),
                  child: Stack(
                    children: [
                      // Moving Soft Translucent Active Pill Lens (borderless at rest like reference)
                      AnimatedPositioned(
                        duration: Duration(milliseconds: _isDragging ? 45 : 340),
                        curve: _isDragging ? Curves.linear : Curves.easeOutBack,
                        left: lensLeft,
                        top: 5,
                        bottom: 5,
                        width: lensWidth,
                        child: AnimatedScale(
                          scale: _isDragging ? 1.12 : 1.0,
                          duration: const Duration(milliseconds: 180),
                          curve: Curves.easeOutBack,
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30),
                              color: isDark
                                  ? Colors.white.withValues(alpha: _isDragging ? 0.18 : 0.12)
                                  : Colors.black.withValues(alpha: _isDragging ? 0.11 : 0.07),
                              border: _isDragging
                                  ? Border.all(
                                      color: Colors.white.withValues(alpha: isDark ? 0.22 : 0.55),
                                      width: 0.8,
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      ),
                        // Tab Icons & Labels
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: innerPadding),
                          child: Row(
                            children: List.generate(count, (index) {
                              final item = widget.items[index];
                              final active = index == highlightedIndex;
                              final inactiveColor = isDark
                                  ? Colors.white.withValues(alpha: 0.82)
                                  : Colors.black.withValues(alpha: 0.65);

                              return Expanded(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () {
                                    HapticFeedback.lightImpact();
                                    widget.onSelect(index);
                                  },
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      AnimatedScale(
                                        scale: active ? (_isDragging ? 1.16 : 1.06) : 0.96,
                                        duration: const Duration(milliseconds: 220),
                                        curve: Curves.easeOutBack,
                                        child: item.iconBuilder != null
                                            ? item.iconBuilder!(
                                                active,
                                                active ? widget.accentColor : inactiveColor,
                                                22,
                                              )
                                            : (item.label == 'Home'
                                                ? IosHomeIcon(
                                                    size: 22,
                                                    color: active ? widget.accentColor : inactiveColor,
                                                    filled: active,
                                                  )
                                                : Icon(
                                                    active ? item.activeIcon : item.icon,
                                                    size: 22,
                                                    color: active ? widget.accentColor : inactiveColor,
                                                  )),
                                      ),
                                      const SizedBox(height: 3),
                                      AnimatedDefaultTextStyle(
                                        duration: const Duration(milliseconds: 180),
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: active ? FontWeight.w500 : FontWeight.w400,
                                          color: active ? widget.accentColor : inactiveColor,
                                          letterSpacing: -0.1,
                                        ),
                                        child: Text(
                                          item.label,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Subtle staggered entrance for cards and lists.
class SmoothEntrance extends StatefulWidget {
  final Widget child;
  final int index;

  const SmoothEntrance({super.key, required this.child, this.index = 0});

  @override
  State<SmoothEntrance> createState() => _SmoothEntranceState();
}

class _SmoothEntranceState extends State<SmoothEntrance> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
    _slide = Tween<Offset>(begin: const Offset(0, 0.03), end: Offset.zero).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    Future.delayed(Duration(milliseconds: (widget.index * 35).clamp(0, 180)), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}

/// Circular theme-tinted product icon badge matching the exact reference style
/// (including a custom split-AC indoor unit icon with airflow lines for airConditioners).
class ProductCategoryBadge extends StatelessWidget {
  final ProductCategory category;
  final double size;
  final double iconSize;

  const ProductCategoryBadge({
    super.key,
    required this.category,
    this.size = 46,
    this.iconSize = 22,
  });

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: accent.withValues(alpha: isDark ? 0.16 : 0.13),
      ),
      alignment: Alignment.center,
      child: category == ProductCategory.airConditioners
          ? CustomPaint(
              size: Size.square(iconSize),
              painter: _SplitAcIconPainter(color: accent),
            )
          : Icon(
              categoryIcon(category),
              size: iconSize,
              color: accent,
            ),
    );
  }
}

class _SplitAcIconPainter extends CustomPainter {
  final Color color;

  const _SplitAcIconPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Indoor split AC body
    final bodyPaint = Paint()
      ..color = color
      ..isAntiAlias = true
      ..style = PaintingStyle.fill;

    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.06, h * 0.14, w * 0.88, h * 0.42),
      Radius.circular(w * 0.14),
    );
    canvas.drawRRect(bodyRect, bodyPaint);

    // Recessed vent louver slot
    final slotPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.42)
      ..isAntiAlias = true
      ..style = PaintingStyle.fill;
    final slotRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.16, h * 0.42, w * 0.68, h * 0.08),
      Radius.circular(w * 0.04),
    );
    canvas.drawRRect(slotRect, slotPaint);

    // Three gentle airflow waves beneath unit
    final wavePaint = Paint()
      ..color = color
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.08
      ..strokeCap = StrokeCap.round;

    for (final xFrac in [0.28, 0.50, 0.72]) {
      final path = Path()
        ..moveTo(w * xFrac, h * 0.66)
        ..quadraticBezierTo(
          w * (xFrac + 0.05),
          h * 0.76,
          w * (xFrac - 0.03),
          h * 0.88,
        );
      canvas.drawPath(path, wavePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SplitAcIconPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Returns an accurate device icon for each ProductCategory.
IconData categoryIcon(ProductCategory category) => switch (category) {
      ProductCategory.smartphones => CupertinoIcons.device_phone_portrait,
      ProductCategory.laptopsComputers => CupertinoIcons.device_laptop,
      ProductCategory.tablets => Icons.tablet_mac_rounded,
      ProductCategory.televisions => CupertinoIcons.tv,
      ProductCategory.refrigerators => Icons.kitchen_rounded,
      ProductCategory.washingMachines => Icons.local_laundry_service_rounded,
      ProductCategory.airConditioners => CupertinoIcons.snow,
      ProductCategory.cameras => CupertinoIcons.camera_fill,
      ProductCategory.homeAppliances => Icons.bolt_rounded,
      ProductCategory.networkingDevices => CupertinoIcons.wifi,
      ProductCategory.audioDevices => Icons.headphones_rounded,
      ProductCategory.furniture => Icons.chair_rounded,
      ProductCategory.other => CupertinoIcons.cube_box_fill,
    };

/// Returns a distinct iOS system badge color for each ProductCategory.
Color categoryBadgeColor(ProductCategory category) => switch (category) {
      ProductCategory.smartphones => const Color(0xFF0A84FF),
      ProductCategory.laptopsComputers => const Color(0xFF5E5CE6),
      ProductCategory.tablets => const Color(0xFF32ADE6),
      ProductCategory.televisions => const Color(0xFFBF5AF2),
      ProductCategory.refrigerators => const Color(0xFF30B0C7),
      ProductCategory.washingMachines => const Color(0xFF0A84FF),
      ProductCategory.airConditioners => const Color(0xFF32ADE6),
      ProductCategory.cameras => const Color(0xFFFF375F),
      ProductCategory.homeAppliances => const Color(0xFFFF9F0A),
      ProductCategory.networkingDevices => const Color(0xFF30D158),
      ProductCategory.audioDevices => const Color(0xFFFF6B4A),
      ProductCategory.furniture => const Color(0xFFAC8E68),
      ProductCategory.other => const Color(0xFF8E8E93),
    };
