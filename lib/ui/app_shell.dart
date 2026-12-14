import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../logic/vault_controller.dart';
import 'screens/calendar_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/products_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/vault_lock_screen.dart';
import 'widgets/liquid_glass.dart';

class AppShell extends StatefulWidget {
  final VaultController controller;

  const AppShell({super.key, required this.controller});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  int _index = 0;
  bool _unlocked = false;
  bool _wasPaused = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _wasPaused = true;
    } else if (state == AppLifecycleState.resumed && _wasPaused) {
      _wasPaused = false;
      if (widget.controller.preferences.biometricLockEnabled && _unlocked) {
        setState(() => _unlocked = false);
      }
    }
  }

  static Widget _buildHomeIcon(bool active, Color color, double size) =>
      IosHomeIcon(size: size, color: color, filled: active);

  static const List<LiquidDockItem> _tabs = [
    LiquidDockItem(
      icon: CupertinoIcons.house,
      activeIcon: CupertinoIcons.house_fill,
      label: 'Home',
      iconBuilder: _buildHomeIcon,
    ),
    LiquidDockItem(
      icon: CupertinoIcons.cube_box,
      activeIcon: CupertinoIcons.cube_box_fill,
      label: 'Products',
    ),
    LiquidDockItem(
      icon: CupertinoIcons.clock,
      activeIcon: CupertinoIcons.clock_fill,
      label: 'Timeline',
    ),
    LiquidDockItem(
      icon: CupertinoIcons.gear,
      activeIcon: CupertinoIcons.gear_solid,
      label: 'Settings',
    ),
  ];

  void _openAddProduct() {
    showAddProductSheet(context, widget.controller);
  }

  void _goToTab(int tab) {
    if (_index == tab) return;
    setState(() => _index = tab);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final accent = Theme.of(context).colorScheme.primary;
        final onAccent = Theme.of(context).colorScheme.onPrimary;
        final isDark = Theme.of(context).brightness == Brightness.dark;

        if (widget.controller.isLoading) {
          return const Scaffold(
            body: Center(child: CupertinoActivityIndicator(radius: 14)),
          );
        }

        if (widget.controller.preferences.biometricLockEnabled && !_unlocked) {
          return VaultLockScreen(
            onUnlocked: () => setState(() => _unlocked = true),
          );
        }

        final pages = [
          DashboardScreen(
            controller: widget.controller,
            onNavigateTab: _goToTab,
            onQuickAdd: _openAddProduct,
          ),
          ProductsScreen(
            controller: widget.controller,
            onAddProduct: _openAddProduct,
          ),
          CalendarScreen(
            controller: widget.controller,
            onAddProduct: _openAddProduct,
          ),
          SettingsScreen(
            controller: widget.controller,
            isRootTab: true,
            onLockNow: () => setState(() => _unlocked = false),
          ),
        ];

        final isWide = MediaQuery.of(context).size.width >= 900;

        if (isWide) {
          return Scaffold(
            body: Row(
              children: [
                Container(
                  width: 244,
                  margin: const EdgeInsets.all(14),
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF141416) : Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.08)
                          : Colors.black.withValues(alpha: 0.06),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        child: Row(
                          children: [
                            Image.asset(
                              'assets/icon/app_icon.png',
                              width: 34,
                              height: 34,
                            ),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: Text(
                                'WarrantyVault',
                                style: TextStyle(
                                  fontWeight: FontWeight.w400,
                                  fontSize: 16,
                                  letterSpacing: -0.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      ...List.generate(_tabs.length, (i) {
                        final item = _tabs[i];
                        final active = i == _index;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: IosBouncyTap(
                            onTap: () => _goToTab(i),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                color: active ? accent.withValues(alpha: 0.16) : Colors.transparent,
                              ),
                              child: Row(
                                children: [
                                  if (item.iconBuilder != null)
                                    item.iconBuilder!(
                                      active,
                                      active
                                          ? accent
                                          : Theme.of(context).colorScheme.onSurfaceVariant,
                                      19,
                                    )
                                  else
                                    Icon(
                                      active ? item.activeIcon : item.icon,
                                      size: 19,
                                      color: active
                                          ? accent
                                          : Theme.of(context).colorScheme.onSurfaceVariant,
                                    ),
                                  const SizedBox(width: 12),
                                  Text(
                                    item.label,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: active ? FontWeight.w500 : FontWeight.w400,
                                      color: active
                                          ? accent
                                          : Theme.of(context).colorScheme.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                      const Spacer(),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _openAddProduct,
                          icon: const Icon(CupertinoIcons.add, size: 18),
                          label: const Text('Add Product'),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 240),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    child: KeyedSubtree(
                      key: ValueKey(_index),
                      child: pages[_index],
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        // Mobile / Tablet iOS 27 Layout with 4-tab Liquid Glass Pill Dock & circular '+' FAB
        return Scaffold(
          extendBody: true,
          body: Stack(
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: ScaleTransition(
                      scale: Tween<double>(begin: 0.985, end: 1.0).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: KeyedSubtree(
                  key: ValueKey(_index),
                  child: pages[_index],
                ),
              ),
              // Floating '+' circular button right above the dock (hidden on Settings tab)
              if (_index != 3)
                Positioned(
                  right: 18,
                  bottom: MediaQuery.of(context).padding.bottom + 94,
                  child: IosFloatingAddButton(
                    onTap: _openAddProduct,
                    accentColor: accent,
                    iconColor: onAccent,
                  ),
                ),
              // Floating iOS 27 Liquid Glass Pill Dock
              Positioned(
                left: 16,
                right: 16,
                bottom: MediaQuery.of(context).padding.bottom + 12,
                child: IosLiquidGlassDock(
                  items: _tabs,
                  currentIndex: _index,
                  onSelect: _goToTab,
                  accentColor: accent,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
