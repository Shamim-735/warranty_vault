import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/categories.dart';
import '../../core/utils/warranty_utils.dart';
import '../../data/models/models.dart';
import '../../logic/vault_controller.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/status_badge.dart';
import 'product_detail_screen.dart';

/// Unified Warranty Timeline & Calendar screen showing EVERY product's warranty
/// time left (years, months, days) + progress bar, plus an optional Calendar view.
class CalendarScreen extends StatefulWidget {
  final VaultController controller;
  final VoidCallback onAddProduct;

  const CalendarScreen({
    super.key,
    required this.controller,
    required this.onAddProduct,
  });

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  String _mode = 'timeline'; // 'timeline' | 'calendar'
  String _statusFilter = 'all'; // 'all' | 'active' | 'expiring' | 'expired'
  late DateTime _focusedMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _focusedMonth = DateTime(now.year, now.month, 1);
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  void _shiftMonth(int delta) {
    setState(() {
      _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + delta, 1);
    });
  }

  void _jumpToday() {
    final now = DateTime.now();
    setState(() {
      _focusedMonth = DateTime(now.year, now.month, 1);
      _selectedDate = DateTime(now.year, now.month, now.day);
    });
  }

  Future<void> _showMonthYearPicker(BuildContext context) async {
    var tempYear = _focusedMonth.year;
    var tempMonth = _focusedMonth.month;
    const monthNames = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final years = List<int>.generate(26, (i) => 2015 + i); // 2015..2040

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        final accent = Theme.of(ctx).colorScheme.primary;
        final onAccent = Theme.of(ctx).colorScheme.onPrimary;
        final muted = Theme.of(ctx).colorScheme.onSurfaceVariant;

        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Container(
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 22),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF161618) : Colors.white,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.1)
                      : Colors.black.withValues(alpha: 0.06),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Select Month & Year',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w400),
                      ),
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        onPressed: () {
                          final maxDay = DateUtils.getDaysInMonth(tempYear, tempMonth);
                          final clampedDay = _selectedDate.day.clamp(1, maxDay);
                          setState(() {
                            _focusedMonth = DateTime(tempYear, tempMonth, 1);
                            _selectedDate = DateTime(tempYear, tempMonth, clampedDay);
                          });
                          Navigator.of(ctx).pop();
                        },
                        child: Text(
                          'Done',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w500,
                            color: accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text('Year', style: TextStyle(fontSize: 12.5, color: muted)),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: years.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (_, idx) {
                        final y = years[idx];
                        final selected = y == tempYear;
                        return IosBouncyTap(
                          onTap: () => setModalState(() => tempYear = y),
                          pressedScale: 0.92,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              color: selected
                                  ? accent
                                  : (isDark ? const Color(0xFF242426) : const Color(0xFFE5E5EA)),
                            ),
                            child: Text(
                              '$y',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                                color: selected
                                    ? onAccent
                                    : Theme.of(ctx).colorScheme.onSurface,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Month', style: TextStyle(fontSize: 12.5, color: muted)),
                  const SizedBox(height: 8),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 12,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 2.35,
                    ),
                    itemBuilder: (_, idx) {
                      final m = idx + 1;
                      final selected = m == tempMonth;
                      return IosBouncyTap(
                        onTap: () => setModalState(() => tempMonth = m),
                        pressedScale: 0.93,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: selected
                                ? accent
                                : (isDark ? const Color(0xFF242426) : const Color(0xFFE5E5EA)),
                          ),
                          child: Text(
                            monthNames[idx],
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                              color: selected
                                  ? onAccent
                                  : Theme.of(ctx).colorScheme.onSurface,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    final onAccent = Theme.of(context).colorScheme.onPrimary;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return SafeArea(
      bottom: false,
      child: ListView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 175),
        children: [
          IosLargeTitleHeader(
            title: 'Timeline',
            actions: [
              if (_mode == 'calendar')
                IosBouncyTap(
                  onTap: _jumpToday,
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.1)
                            : Colors.black.withValues(alpha: 0.06),
                      ),
                    ),
                    child: const Text(
                      'Today',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w400),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),

          // Clean 2-way toggle: Timeline (All Products) | Calendar
          IosSegmentedControl<String>(
            selected: _mode,
            items: const [
              ('timeline', 'All Timelines'),
              ('calendar', 'Calendar'),
            ],
            onChanged: (v) => setState(() => _mode = v),
          ),
          const SizedBox(height: 16),

          if (_mode == 'timeline')
            ..._buildTimelineView(context, muted)
          else
            ..._buildCalendarView(context, accent, onAccent, muted),
        ],
      ),
    );
  }

  List<Widget> _buildTimelineView(BuildContext context, Color muted) {
    final all = widget.controller.allWarrantyTimelines;
    final filtered = all.where((e) {
      final s = e.warranty.computed.status;
      if (_statusFilter == 'active') return s == WarrantyStatus.active;
      if (_statusFilter == 'expiring') return s == WarrantyStatus.expiringSoon;
      if (_statusFilter == 'expired') return s == WarrantyStatus.expired;
      return true;
    }).toList();

    return [
      IosSegmentedControl<String>(
        selected: _statusFilter,
        items: const [
          ('all', 'All'),
          ('active', 'Active'),
          ('expiring', 'Expiring'),
          ('expired', 'Expired'),
        ],
        onChanged: (v) => setState(() => _statusFilter = v),
      ),
      const SizedBox(height: 18),

      if (filtered.isEmpty)
        IosEmptyState(
          icon: CupertinoIcons.clock,
          title: all.isEmpty ? 'No Warranties Tracked' : 'No Matching Warranties',
          subtitle: all.isEmpty
              ? 'Add a product to see its full warranty countdown in years, months, and days.'
              : 'Try switching the status filter above.',
          actionLabel: all.isEmpty ? 'Add Product' : null,
          onAction: all.isEmpty ? widget.onAddProduct : null,
        )
      else
        for (int i = 0; i < filtered.length; i++) ...[
          IosBouncyTap(
            pressedScale: 0.985,
            onTap: () => Navigator.of(context).push(
              CupertinoPageRoute<void>(
                builder: (_) => ProductDetailScreen(
                  controller: widget.controller,
                  productId: filtered[i].product.id,
                ),
              ),
            ),
            child: IosGroupedCard(
              padding: const EdgeInsets.all(16),
              borderRadius: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      ProductCategoryBadge(
                        category: filtered[i].product.category,
                        size: 40,
                        iconSize: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              filtered[i].product.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.w400,
                                fontSize: 15.5,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${filtered[i].warranty.warrantyType.label} • ${filtered[i].warranty.provider}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12.5, color: muted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge(status: filtered[i].warranty.computed.status),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    WarrantyUtils.formatTimeRemaining(
                      startDate: filtered[i].warranty.startDate,
                      endDate: filtered[i].warranty.endDate,
                    ),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      letterSpacing: -0.2,
                      color: warrantyStatusColor(
                        filtered[i].warranty.computed.status,
                        accent: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  WarrantyTimelineBar(
                    startDate: filtered[i].warranty.startDate,
                    endDate: filtered[i].warranty.endDate,
                    status: filtered[i].warranty.computed.status,
                    showDates: true,
                  ),
                ],
              ),
            ),
          ),
          if (i < filtered.length - 1) const SizedBox(height: 12),
        ],
    ];
  }

  List<Widget> _buildCalendarView(
    BuildContext context,
    Color accent,
    Color onAccent,
    Color muted,
  ) {
    final monthEntries = <({ProductItem product, WarrantyRecord warranty})>[];
    final eventDays = <int>{};
    for (final p in widget.controller.activeProducts) {
      for (final w in p.warranties) {
        if (w.endDate.year == _focusedMonth.year && w.endDate.month == _focusedMonth.month) {
          monthEntries.add((product: p, warranty: w));
          eventDays.add(w.endDate.day);
        }
      }
    }
    monthEntries.sort((a, b) => a.warranty.endDate.compareTo(b.warranty.endDate));

    final selectedEntries = monthEntries
        .where((e) =>
            e.warranty.endDate.year == _selectedDate.year &&
            e.warranty.endDate.month == _selectedDate.month &&
            e.warranty.endDate.day == _selectedDate.day)
        .toList();

    final daysInMonth = DateUtils.getDaysInMonth(_focusedMonth.year, _focusedMonth.month);
    final firstWeekdayOffset = _focusedMonth.weekday % 7;
    final totalCells = firstWeekdayOffset + daysInMonth;
    final monthLabel = DateFormat('MMMM yyyy').format(_focusedMonth);
    final selectedDayHeader = DateFormat('EEEE, MMMM d').format(_selectedDate);

    return [
      IosGroupedCard(
        borderRadius: 22,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        child: Column(
          children: [
            Row(
              children: [
                IosBouncyTap(
                  onTap: () => _showMonthYearPicker(context),
                  pressedScale: 0.95,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        monthLabel,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w400,
                          letterSpacing: -0.3,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Icon(CupertinoIcons.chevron_down, size: 14, color: accent),
                    ],
                  ),
                ),
                const Spacer(),
                IosBouncyTap(
                  onTap: () => _shiftMonth(-1),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(CupertinoIcons.chevron_left, size: 17, color: muted),
                  ),
                ),
                const SizedBox(width: 8),
                IosBouncyTap(
                  onTap: () => _shiftMonth(1),
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: Icon(CupertinoIcons.chevron_right, size: 17, color: muted),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: const ['S', 'M', 'T', 'W', 'T', 'F', 'S']
                  .map(
                    (d) => Expanded(
                      child: Center(
                        child: Text(
                          d,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF8E8E93),
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: totalCells,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 6,
                crossAxisSpacing: 4,
                childAspectRatio: 1.05,
              ),
              itemBuilder: (context, index) {
                if (index < firstWeekdayOffset) return const SizedBox.shrink();
                final day = index - firstWeekdayOffset + 1;
                final date = DateTime(_focusedMonth.year, _focusedMonth.month, day);
                final isSelected = date.year == _selectedDate.year &&
                    date.month == _selectedDate.month &&
                    date.day == _selectedDate.day;
                final hasEvent = eventDays.contains(day);

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _selectedDate = date),
                  child: Center(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? accent : Colors.transparent,
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Text(
                            '$day',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                              color: isSelected
                                  ? onAccent
                                  : Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          if (hasEvent && !isSelected)
                            Positioned(
                              bottom: 3,
                              child: Container(
                                width: 4.5,
                                height: 4.5,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: accent,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      Text(
        selectedDayHeader,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w400,
          letterSpacing: -0.4,
        ),
      ),
      const SizedBox(height: 10),
      if (selectedEntries.isEmpty)
        IosEmptyState(
          icon: CupertinoIcons.calendar,
          title: 'No Expirations on This Day',
          subtitle: monthEntries.isEmpty
              ? 'Nothing expires in $monthLabel.'
              : '${monthEntries.length} expiration(s) on other days in $monthLabel.',
        )
      else
        IosGroupedCard(
          child: Column(
            children: [
              for (int i = 0; i < selectedEntries.length; i++) ...[
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: IosIconBadge(
                    icon: categoryIcon(selectedEntries[i].product.category),
                    color: accent.withValues(alpha: 0.14),
                    iconColor: accent,
                    size: 36,
                    iconSize: 18,
                  ),
                  title: Text(
                    selectedEntries[i].product.name,
                    style: const TextStyle(fontWeight: FontWeight.w400, fontSize: 15),
                  ),
                  subtitle: Text(
                    WarrantyUtils.formatTimeRemaining(
                      startDate: selectedEntries[i].warranty.startDate,
                      endDate: selectedEntries[i].warranty.endDate,
                    ),
                    style: TextStyle(
                      fontSize: 12.5,
                      color: warrantyStatusColor(selectedEntries[i].warranty.computed.status, accent: accent),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  trailing: StatusBadge(status: selectedEntries[i].warranty.computed.status),
                  onTap: () => Navigator.of(context).push(
                    CupertinoPageRoute<void>(
                      builder: (_) => ProductDetailScreen(
                        controller: widget.controller,
                        productId: selectedEntries[i].product.id,
                      ),
                    ),
                  ),
                ),
                if (i < selectedEntries.length - 1) const Divider(indent: 66, endIndent: 16),
              ],
            ],
          ),
        ),
    ];
  }
}
