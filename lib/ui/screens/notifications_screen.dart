import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../../core/utils/warranty_utils.dart';
import '../../logic/vault_controller.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/status_badge.dart';
import 'product_detail_screen.dart';

class NotificationsScreen extends StatelessWidget {
  final VaultController controller;

  const NotificationsScreen({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final prefs = controller.preferences;
    final alerts = controller.upcomingAlerts;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    return SafeArea(
      bottom: false,
      child: ListView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 175),
        children: [
          const IosLargeTitleHeader(
            eyebrow: 'WARRANTY REMINDERS',
            title: 'Alerts',
          ),
          const SizedBox(height: 18),

          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 8),
            child: Text(
              'Reminder Schedule',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: muted),
            ),
          ),
          IosGroupedCard(
            child: Column(
              children: [
                _IosToggleRow(
                  icon: CupertinoIcons.bell_fill,
                  badgeColor: const Color(0xFFFF453A),
                  title: '30 days before expiry',
                  value: prefs.remind30Days,
                  onChanged: (v) => controller.updatePreferences(prefs.copyWith(remind30Days: v)),
                ),
                const Divider(indent: 62, endIndent: 16),
                _IosToggleRow(
                  icon: CupertinoIcons.clock_fill,
                  badgeColor: const Color(0xFFFF9F0A),
                  title: '7 days before expiry',
                  value: prefs.remind7Days,
                  onChanged: (v) => controller.updatePreferences(prefs.copyWith(remind7Days: v)),
                ),
                const Divider(indent: 62, endIndent: 16),
                _IosToggleRow(
                  icon: CupertinoIcons.alarm_fill,
                  badgeColor: const Color(0xFF0A84FF),
                  title: '1 day before expiry',
                  value: prefs.remind1Day,
                  onChanged: (v) => controller.updatePreferences(prefs.copyWith(remind1Day: v)),
                ),
                const Divider(indent: 62, endIndent: 16),
                _IosToggleRow(
                  icon: CupertinoIcons.exclamationmark_circle_fill,
                  badgeColor: const Color(0xFFBF5AF2),
                  title: 'On expiration day',
                  value: prefs.remindOnExpiry,
                  onChanged: (v) => controller.updatePreferences(prefs.copyWith(remindOnExpiry: v)),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 22),
            child: Text(
              'Applied automatically to all registered warranties in your vault.',
              style: TextStyle(fontSize: 12.5, color: muted, height: 1.35),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 8),
            child: Text(
              'Active Alerts (${alerts.length})',
              style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: muted),
            ),
          ),
          if (alerts.isEmpty)
            const IosEmptyState(
              icon: CupertinoIcons.sun_max_fill,
              title: 'All Clear Today',
              subtitle: 'No warranties are expiring within the next 30 days.',
            )
          else
            IosGroupedCard(
              child: Column(
                children: [
                  for (int i = 0; i < alerts.length; i++) ...[
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      leading: IosIconBadge(
                        icon: CupertinoIcons.bell_fill,
                        color: alerts[i].daysRemaining < 0
                            ? const Color(0xFFFF453A)
                            : const Color(0xFFFF9F0A),
                        size: 32,
                        iconSize: 16,
                      ),
                      title: Text(
                        alerts[i].productName,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                      ),
                      subtitle: Text(
                        '${alerts[i].warranty.warrantyType.label} • Ends ${WarrantyUtils.formatDate(alerts[i].warranty.endDate)}',
                        style: TextStyle(fontSize: 12.5, color: muted),
                      ),
                      trailing: StatusBadge(
                        status: alerts[i].warranty.computed.status,
                        customLabel: alerts[i].daysRemaining < 0
                            ? 'Expired'
                            : '${alerts[i].daysRemaining}d left',
                      ),
                      onTap: () => Navigator.of(context).push(
                        CupertinoPageRoute<void>(
                          builder: (_) => ProductDetailScreen(
                            controller: controller,
                            productId: alerts[i].productId,
                          ),
                        ),
                      ),
                    ),
                    if (i < alerts.length - 1) const Divider(indent: 62, endIndent: 16),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _IosToggleRow extends StatelessWidget {
  final IconData icon;
  final Color badgeColor;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _IosToggleRow({
    required this.icon,
    required this.badgeColor,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          IosIconBadge(icon: icon, color: badgeColor, size: 32, iconSize: 16),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w500),
            ),
          ),
          CupertinoSwitch(
            value: value,
            activeTrackColor: const Color(0xFF30D158),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
