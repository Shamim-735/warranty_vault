import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/biometric_auth_service.dart';
import '../../core/theme/app_theme.dart';
import '../../logic/vault_controller.dart';
import '../widgets/liquid_glass.dart';

class SettingsScreen extends StatefulWidget {
  final VaultController controller;
  final bool isRootTab;
  final VoidCallback? onLockNow;

  const SettingsScreen({
    super.key,
    required this.controller,
    this.isRootTab = true,
    this.onLockNow,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _collapsed = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      final shouldCollapse = _scrollController.offset > 44;
      if (shouldCollapse != _collapsed) {
        setState(() => _collapsed = shouldCollapse);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final confirmed = await showCupertinoDialog<bool>(
      context: context,
      builder: (ctx) => CupertinoAlertDialog(
        title: const Text('Delete All Data?'),
        content: const Padding(
          padding: EdgeInsets.only(top: 6),
          child: Text(
            'All registered products, warranties, documents, and repair records will be permanently removed from this device.',
          ),
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.controller.clearAllData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final prefs = widget.controller.preferences;
    final accent = Theme.of(context).colorScheme.primary;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final topPad = MediaQuery.of(context).padding.top;

    final body = Stack(
      children: [
        ListView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          padding: EdgeInsets.fromLTRB(
            18,
            topPad + (widget.isRootTab ? 16 : 64),
            18,
            widget.isRootTab ? 130 : 48,
          ),
          children: [
            const Text(
              'Settings',
              style: TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w400,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 18),

            // Appearance
            const _SectionHeader('Appearance'),
            IosGroupedCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Theme',
                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w400),
                  ),
                  const SizedBox(height: 12),
                  IosSegmentedControl<AppThemeMode>(
                    selected: prefs.themeMode,
                    items: const [
                      (AppThemeMode.system, 'System'),
                      (AppThemeMode.light, 'Light'),
                      (AppThemeMode.dark, 'Dark'),
                    ],
                    onChanged: (mode) => widget.controller.updatePreferences(
                      prefs.copyWith(themeMode: mode),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Accent Color',
                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w400),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: AppAccentTheme.values.map((choice) {
                      final selected = prefs.accentTheme == choice;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: choice == AppAccentTheme.values.last ? 0 : 8,
                          ),
                          child: _AccentChip(
                            themeChoice: choice,
                            selected: selected,
                            onTap: () => widget.controller.updatePreferences(
                              prefs.copyWith(accentTheme: choice),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Security
            const _SectionHeader('Security'),
            IosGroupedCard(
              child: Column(
                children: [
                  _SettingsToggleRow(
                    icon: Icons.fingerprint_rounded,
                    badgeColor: accent,
                    title: 'Fingerprint Lock',
                    value: prefs.biometricLockEnabled,
                    onChanged: (enable) async {
                      if (enable) {
                        final res = await BiometricAuthService.authenticate(
                          reason: 'Confirm your fingerprint to enable Vault Lock',
                        );
                        if (!res.authenticated) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(res.message ?? 'Fingerprint setup cancelled.'),
                              ),
                            );
                          }
                          return;
                        }
                      }
                      await widget.controller.updatePreferences(
                        prefs.copyWith(biometricLockEnabled: enable),
                      );
                    },
                  ),
                  if (prefs.biometricLockEnabled && widget.onLockNow != null) ...[
                    const Divider(indent: 62, endIndent: 16),
                    _SettingsNavRow(
                      icon: CupertinoIcons.lock_fill,
                      badgeColor: accent,
                      title: 'Lock Vault Now',
                      showChevron: false,
                      onTap: widget.onLockNow!,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Reminders (single clean home — no duplication!)
            const _SectionHeader('Expiry Reminders'),
            IosGroupedCard(
              child: Column(
                children: [
                  _SettingsToggleRow(
                    icon: CupertinoIcons.bell_fill,
                    badgeColor: accent,
                    title: '30 days before',
                    value: prefs.remind30Days,
                    onChanged: (v) => widget.controller.updatePreferences(
                      prefs.copyWith(remind30Days: v),
                    ),
                  ),
                  const Divider(indent: 62, endIndent: 16),
                  _SettingsToggleRow(
                    icon: CupertinoIcons.clock_fill,
                    badgeColor: accent,
                    title: '7 days before',
                    value: prefs.remind7Days,
                    onChanged: (v) => widget.controller.updatePreferences(
                      prefs.copyWith(remind7Days: v),
                    ),
                  ),
                  const Divider(indent: 62, endIndent: 16),
                  _SettingsToggleRow(
                    icon: CupertinoIcons.alarm_fill,
                    badgeColor: accent,
                    title: '1 day before',
                    value: prefs.remind1Day,
                    onChanged: (v) => widget.controller.updatePreferences(
                      prefs.copyWith(remind1Day: v),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Data & Preferences
            const _SectionHeader('Data & Preferences'),
            IosGroupedCard(
              child: Column(
                children: [
                  _SettingsNavRow(
                    icon: CupertinoIcons.sparkles,
                    badgeColor: accent,
                    title: 'Load Sample Products',
                    onTap: () async {
                      await widget.controller.loadDemoData();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Loaded sample products for testing.')),
                        );
                      }
                    },
                  ),
                  const Divider(indent: 62, endIndent: 16),
                  _SettingsNavRow(
                    icon: CupertinoIcons.doc_on_clipboard_fill,
                    badgeColor: accent,
                    title: 'Export Backup (JSON)',
                    onTap: () async {
                      final json = widget.controller.exportVaultJson();
                      await Clipboard.setData(ClipboardData(text: json));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('JSON backup copied to clipboard.')),
                        );
                      }
                    },
                  ),
                  const Divider(indent: 62, endIndent: 16),
                  _SettingsNavRow(
                    icon: CupertinoIcons.trash_fill,
                    badgeColor: const Color(0xFFFF453A),
                    title: 'Delete All Data',
                    titleColor: const Color(0xFFFF453A),
                    showChevron: false,
                    onTap: () => _confirmClearAll(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            Center(
              child: Column(
                children: [
                  Image.asset(
                    'assets/icon/app_icon.png',
                    width: 42,
                    height: 42,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'WarrantyVault',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: muted),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Version 1.0 • Stored privately on this device',
                    style: TextStyle(fontSize: 12, color: muted.withValues(alpha: 0.75)),
                  ),
                ],
              ),
            ),
          ],
        ),

        if (!widget.isRootTab || _collapsed)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: _collapsed ? 22 : 0,
                  sigmaY: _collapsed ? 22 : 0,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.only(top: topPad + 6, left: 16, right: 16, bottom: 10),
                  color: _collapsed
                      ? (isDark
                          ? Colors.black.withValues(alpha: 0.65)
                          : Colors.white.withValues(alpha: 0.75))
                      : Colors.transparent,
                  child: Row(
                    children: [
                      if (!widget.isRootTab)
                        IosGlassCircleButton(
                          icon: CupertinoIcons.back,
                          onTap: () => Navigator.of(context).pop(),
                        )
                      else
                        const SizedBox(width: 42),
                      Expanded(
                        child: AnimatedOpacity(
                          opacity: _collapsed ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 180),
                          child: const Text(
                            'Settings',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w400),
                          ),
                        ),
                      ),
                      const SizedBox(width: 42),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );

    if (widget.isRootTab) return body;
    return Scaffold(body: body);
  }
}

class _SectionHeader extends StatelessWidget {
  final String text;
  const _SectionHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 14, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _SettingsToggleRow extends StatelessWidget {
  final IconData icon;
  final Color badgeColor;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsToggleRow({
    required this.icon,
    required this.badgeColor,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      child: Row(
        children: [
          IosIconBadge(icon: icon, color: badgeColor.withValues(alpha: 0.14), iconColor: badgeColor, size: 34, iconSize: 16),
          const SizedBox(width: 14),
          Expanded(
            child: Text(title, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w400)),
          ),
          CupertinoSwitch(
            value: value,
            activeTrackColor: Theme.of(context).colorScheme.primary,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _SettingsNavRow extends StatelessWidget {
  final IconData icon;
  final Color badgeColor;
  final String title;
  final Color? titleColor;
  final String? trailingText;
  final bool showChevron;
  final VoidCallback onTap;

  const _SettingsNavRow({
    required this.icon,
    required this.badgeColor,
    required this.title,
    this.titleColor,
    this.trailingText,
    this.showChevron = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return IosBouncyTap(
      pressedScale: 0.985,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
        child: Row(
          children: [
            IosIconBadge(icon: icon, color: badgeColor.withValues(alpha: 0.14), iconColor: badgeColor, size: 34, iconSize: 16),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w400,
                  color: titleColor,
                ),
              ),
            ),
            if (trailingText != null)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(trailingText!, style: TextStyle(fontSize: 15, color: muted)),
              ),
            if (showChevron) Icon(CupertinoIcons.chevron_right, size: 16, color: muted),
          ],
        ),
      ),
    );
  }
}

class _AccentChip extends StatelessWidget {
  final AppAccentTheme themeChoice;
  final bool selected;
  final VoidCallback onTap;

  const _AccentChip({
    required this.themeChoice,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IosBouncyTap(
      onTap: onTap,
      pressedScale: 0.92,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: selected
              ? themeChoice.primary.withValues(alpha: isDark ? 0.18 : 0.14)
              : (isDark ? const Color(0xFF1C1C1E) : const Color(0xFFF2F2F7)),
          border: Border.all(
            color: selected ? themeChoice.primary : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: themeChoice.primary,
                boxShadow: selected
                    ? [
                        BoxShadow(
                          color: themeChoice.primary.withValues(alpha: 0.45),
                          blurRadius: 10,
                        ),
                      ]
                    : null,
              ),
              child: selected
                  ? Icon(CupertinoIcons.check_mark, size: 13, color: themeChoice.onPrimary)
                  : null,
            ),
            const SizedBox(height: 6),
            Text(
              themeChoice.label.split(' ').last,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
