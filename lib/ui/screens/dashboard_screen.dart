import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/utils/warranty_utils.dart';
import '../../logic/vault_controller.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/status_badge.dart';
import 'product_detail_screen.dart';

class DashboardScreen extends StatelessWidget {
  final VaultController controller;
  final void Function(int tabIndex) onNavigateTab;
  final VoidCallback onQuickAdd;

  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onNavigateTab,
    required this.onQuickAdd,
  });

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  void _openQuickSearch(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _QuickSearchSheet(
        controller: controller,
        onOpenProduct: (productId) {
          Navigator.of(ctx).pop();
          Navigator.of(context).push(
            CupertinoPageRoute<void>(
              builder: (_) => ProductDetailScreen(
                controller: controller,
                productId: productId,
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final timelines = controller.allWarrantyTimelines;
    final todayEyebrow = DateFormat('EEEE, MMMM d').format(DateTime.now()).toUpperCase();

    final expiringCount = controller.expiringWarrantiesCount;
    final activeCount = controller.activeWarrantiesCount;
    final expiredCount = controller.expiredWarrantiesCount;

    final statusTitle = controller.totalProducts == 0
        ? 'Your Vault is Ready'
        : expiringCount > 0
            ? '$expiringCount Expiring Soon'
            : 'All Warranties Covered';
    final statusSubtitle = controller.totalProducts == 0
        ? 'Tap + to scan a cash memo or add your first product.'
        : expiringCount > 0
            ? 'Review upcoming expiries before coverage ends.'
            : '$activeCount active warranty${activeCount == 1 ? '' : 's'} tracked offline.';
    final statusRingColor = expiringCount > 0 ? const Color(0xFFF5A623) : accent;

    return SafeArea(
      bottom: false,
      child: ListView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 175),
        children: [
          // Compact greeting header with Search & Settings Liquid Glass buttons aligned inline (zero top void)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        todayEyebrow,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          letterSpacing: 0.7,
                          color: muted,
                        ),
                      ),
                      const SizedBox(height: 3),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          _greeting(),
                          style: const TextStyle(
                            fontSize: 33,
                            fontWeight: FontWeight.w400,
                            letterSpacing: -0.5,
                            height: 1.08,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                IosGlassCircleButton(
                  icon: CupertinoIcons.search,
                  size: 44,
                  iconSize: 19,
                  tooltip: 'Search Vault',
                  onTap: () => _openQuickSearch(context),
                ),
                const SizedBox(width: 14),
                IosGlassCircleButton(
                  icon: CupertinoIcons.gear_solid,
                  size: 44,
                  iconSize: 19,
                  tooltip: 'Settings',
                  onTap: () => onNavigateTab(3),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Status Ring Banner Card (exact previous design)
          SmoothEntrance(
            index: 0,
            child: IosBouncyTap(
              pressedScale: 0.985,
              onTap: controller.totalProducts == 0 ? onQuickAdd : () => onNavigateTab(2),
              child: IosGroupedCard(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                borderRadius: 22,
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: statusRingColor, width: 2.2),
                      ),
                      child: Icon(
                        expiringCount > 0
                            ? CupertinoIcons.exclamationmark
                            : CupertinoIcons.check_mark,
                        size: 20,
                        color: statusRingColor,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            statusTitle,
                            style: const TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w400,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            statusSubtitle,
                            style: TextStyle(
                              fontSize: 13,
                              color: muted,
                              height: 1.3,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(CupertinoIcons.chevron_right, size: 16, color: muted),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Overview 2x2 Grid (Vault Value removed -> replaced with Expired)
          const Text(
            'Overview',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w400,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 14),
          SmoothEntrance(
            index: 1,
            child: Row(
              children: [
                Expanded(
                  child: _OverviewMetricCard(
                    icon: CupertinoIcons.cube_box_fill,
                    iconBg: const Color(0xFF0A84FF),
                    title: 'Products',
                    value: '${controller.totalProducts}',
                    subtitle: 'Registered',
                    onTap: () => onNavigateTab(1),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _OverviewMetricCard(
                    icon: CupertinoIcons.checkmark_shield_fill,
                    iconBg: const Color(0xFF30D158),
                    title: 'Active',
                    value: '$activeCount',
                    subtitle: 'Covered',
                    onTap: () => onNavigateTab(2),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SmoothEntrance(
            index: 2,
            child: Row(
              children: [
                Expanded(
                  child: _OverviewMetricCard(
                    icon: CupertinoIcons.clock_fill,
                    iconBg: const Color(0xFFFF9F0A),
                    title: 'Expiring Soon',
                    value: '$expiringCount',
                    subtitle: 'Within 30 days',
                    onTap: () => onNavigateTab(2),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _OverviewMetricCard(
                    icon: CupertinoIcons.xmark_circle_fill,
                    iconBg: const Color(0xFFFF453A),
                    title: 'Expired',
                    value: '$expiredCount',
                    subtitle: 'Coverage ended',
                    onTap: () => onNavigateTab(2),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 26),

          // Empty State (with glowing Liquid Glass shield checkmark icon) or Grouped Timeline
          if (controller.totalProducts == 0)
            IosEmptyState(
              icon: CupertinoIcons.checkmark_shield_fill,
              customBadge: const LiquidGlassShieldIcon(size: 78, iconSize: 36),
              title: 'Start Your Vault',
              subtitle:
                  'Track receipts, warranties, and exact countdown timelines offline.',
              actionLabel: 'Add First Product',
              onAction: onQuickAdd,
            )
          else if (timelines.isNotEmpty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Warranty Timeline',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w400,
                    letterSpacing: -0.3,
                  ),
                ),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  onPressed: () => onNavigateTab(2),
                  child: Text('See All', style: TextStyle(fontSize: 14, color: accent)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SmoothEntrance(
              index: 3,
              child: IosGroupedCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                borderRadius: 22,
                child: Column(
                  children: [
                    for (int i = 0; i < timelines.take(5).length; i++) ...[
                      _HomeTimelineRow(
                        entry: timelines[i],
                        onTap: () => Navigator.of(context).push(
                          CupertinoPageRoute<void>(
                            builder: (_) => ProductDetailScreen(
                              controller: controller,
                              productId: timelines[i].product.id,
                            ),
                          ),
                        ),
                      ),
                      if (i < timelines.take(5).length - 1) const Divider(height: 1),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QuickSearchSheet extends StatefulWidget {
  final VaultController controller;
  final ValueChanged<String> onOpenProduct;

  const _QuickSearchSheet({
    required this.controller,
    required this.onOpenProduct,
  });

  @override
  State<_QuickSearchSheet> createState() => _QuickSearchSheetState();
}

class _QuickSearchSheetState extends State<_QuickSearchSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final all = widget.controller.activeProducts;
    final q = _query.trim().toLowerCase();
    final results = q.isEmpty
        ? all
        : all.where((p) {
            final hay =
                '${p.name} ${p.brand ?? ''} ${p.modelNumber ?? ''} ${p.serialNumber ?? ''} ${p.merchantName ?? ''}'
                    .toLowerCase();
            return hay.contains(q);
          }).toList();

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.78,
          ),
          padding: EdgeInsets.fromLTRB(
            18,
            12,
            18,
            MediaQuery.of(context).viewInsets.bottom + 22,
          ),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF141416).withValues(alpha: 0.92)
                : Colors.white.withValues(alpha: 0.95),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.12)
                    : Colors.black.withValues(alpha: 0.06),
              ),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search products, brands, serials...',
                  prefixIcon: Icon(CupertinoIcons.search, size: 19),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: 14),
              if (results.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Text(
                    all.isEmpty ? 'No products in your vault yet.' : 'No matching products.',
                    style: TextStyle(fontSize: 14, color: muted),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    itemCount: results.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, idx) {
                      final p = results[idx];
                      return IosBouncyTap(
                        onTap: () => widget.onOpenProduct(p.id),
                        pressedScale: 0.985,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          child: Row(
                            children: [
                              ProductCategoryBadge(
                                category: p.category,
                                size: 38,
                                iconSize: 19,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w400),
                                    ),
                                    if (p.primaryWarranty != null)
                                      Text(
                                        WarrantyUtils.formatTimeRemaining(
                                          startDate: p.primaryWarranty!.startDate,
                                          endDate: p.primaryWarranty!.endDate,
                                          compact: true,
                                        ),
                                        style: TextStyle(fontSize: 12, color: muted),
                                      ),
                                  ],
                                ),
                              ),
                              Icon(CupertinoIcons.chevron_right, size: 15, color: muted),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OverviewMetricCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final String title;
  final String value;
  final String subtitle;
  final VoidCallback onTap;

  const _OverviewMetricCard({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return IosBouncyTap(
      pressedScale: 0.96,
      onTap: onTap,
      child: IosGroupedCard(
        padding: const EdgeInsets.all(16),
        borderRadius: 22,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IosIconBadge(
                  icon: icon,
                  color: iconBg,
                  iconColor: Colors.white,
                  size: 32,
                  iconSize: 16,
                  circle: true,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: muted,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              value,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w400,
                letterSpacing: -0.5,
                height: 1.05,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.5, color: muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeTimelineRow extends StatelessWidget {
  final ({dynamic product, dynamic warranty, int daysRemaining}) entry;
  final VoidCallback onTap;

  const _HomeTimelineRow({required this.entry, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final status = entry.warranty.computed.status;
    final remainingLabel = WarrantyUtils.formatTimeRemaining(
      startDate: entry.warranty.startDate,
      endDate: entry.warranty.endDate,
      compact: true,
    );

    return IosBouncyTap(
      pressedScale: 0.985,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Row(
              children: [
                ProductCategoryBadge(
                  category: entry.product.category,
                  size: 40,
                  iconSize: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        entry.product.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w400, fontSize: 15.5),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        entry.warranty.warrantyType.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                StatusBadge(
                  status: status,
                  customLabel: remainingLabel,
                ),
              ],
            ),
            const SizedBox(height: 11),
            WarrantyTimelineBar(
              startDate: entry.warranty.startDate,
              endDate: entry.warranty.endDate,
              status: status,
              showDates: true,
            ),
          ],
        ),
      ),
    );
  }
}
