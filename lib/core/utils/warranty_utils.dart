import 'package:intl/intl.dart';
import '../constants/categories.dart';

class WarrantyStatusComputation {
  final WarrantyStatus status;
  final int daysRemaining;
  final int daysUntilStart;

  const WarrantyStatusComputation({
    required this.status,
    required this.daysRemaining,
    required this.daysUntilStart,
  });
}

class WarrantyUtils {
  /// Normalizes any DateTime to date-only UTC for exact calendar-day arithmetic.
  static DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  /// Adds calendar months safely with leap-year & month-end clamping.
  static DateTime addCalendarMonths(DateTime start, int months) {
    final totalMonths = start.year * 12 + (start.month - 1) + months;
    final targetYear = totalMonths ~/ 12;
    final targetMonth = (totalMonths % 12) + 1;
    final daysInMonth = DateTime.utc(targetYear, targetMonth + 1, 0).day;
    final clampedDay = start.day > daysInMonth ? daysInMonth : start.day;
    return DateTime.utc(targetYear, targetMonth, clampedDay);
  }

  /// Calculates warranty status strictly from actual dates (never manual status).
  static WarrantyStatusComputation calculateStatus({
    required DateTime startDate,
    required DateTime endDate,
    int expiringSoonDays = 30,
    bool isSuspended = false,
    bool isDisputed = false,
    DateTime? referenceNow,
  }) {
    final now = dateOnly(referenceNow ?? DateTime.now());
    final start = dateOnly(startDate);
    final end = dateOnly(endDate);

    final daysUntilStart = start.difference(now).inDays;
    final daysRemaining = end.difference(now).inDays;

    if (isDisputed) {
      return WarrantyStatusComputation(
        status: WarrantyStatus.disputed,
        daysRemaining: daysRemaining,
        daysUntilStart: daysUntilStart,
      );
    }
    if (isSuspended) {
      return WarrantyStatusComputation(
        status: WarrantyStatus.suspended,
        daysRemaining: daysRemaining,
        daysUntilStart: daysUntilStart,
      );
    }
    if (now.isBefore(start)) {
      return WarrantyStatusComputation(
        status: WarrantyStatus.upcoming,
        daysRemaining: daysRemaining,
        daysUntilStart: daysUntilStart,
      );
    }
    if (daysRemaining < 0) {
      return WarrantyStatusComputation(
        status: WarrantyStatus.expired,
        daysRemaining: daysRemaining,
        daysUntilStart: daysUntilStart,
      );
    }
    if (daysRemaining <= expiringSoonDays) {
      return WarrantyStatusComputation(
        status: WarrantyStatus.expiringSoon,
        daysRemaining: daysRemaining,
        daysUntilStart: daysUntilStart,
      );
    }
    return WarrantyStatusComputation(
      status: WarrantyStatus.active,
      daysRemaining: daysRemaining,
      daysUntilStart: daysUntilStart,
    );
  }

  /// Exact calendar difference (years, months, days) between two date-only values (from <= to).
  static ({int years, int months, int days}) _calendarDiff(DateTime from, DateTime to) {
    var years = to.year - from.year;
    var months = to.month - from.month;
    var days = to.day - from.day;

    if (days < 0) {
      final prevMonthDays = DateTime.utc(to.year, to.month, 0).day;
      days += prevMonthDays;
      months -= 1;
    }
    if (months < 0) {
      months += 12;
      years -= 1;
    }
    if (years < 0) {
      return (years: 0, months: 0, days: 0);
    }
    return (years: years, months: months, days: days);
  }

  /// Formats exact remaining (or elapsed) warranty time in years, months, and days.
  /// Examples: "1y 4m 12d left", "5m 8d left", "14d left", "Expires today", "Expired 2m 5d ago".
  static String formatTimeRemaining({
    required DateTime startDate,
    required DateTime endDate,
    DateTime? referenceNow,
    bool compact = false,
  }) {
    final now = dateOnly(referenceNow ?? DateTime.now());
    final start = dateOnly(startDate);
    final end = dateOnly(endDate);

    if (now.isBefore(start)) {
      final diff = _calendarDiff(now, start);
      return 'Starts in ${_formatParts(diff, compact: compact)}';
    }
    if (now.isAfter(end)) {
      final diff = _calendarDiff(end, now);
      return 'Expired ${_formatParts(diff, compact: compact)} ago';
    }
    if (now.isAtSameMomentAs(end)) {
      return 'Expires today';
    }

    final diff = _calendarDiff(now, end);
    return '${_formatParts(diff, compact: compact)} left';
  }

  static String _formatParts(
    ({int years, int months, int days}) diff, {
    required bool compact,
  }) {
    final parts = <String>[];
    if (diff.years > 0) {
      parts.add(compact ? '${diff.years}y' : '${diff.years} ${diff.years == 1 ? 'yr' : 'yrs'}');
    }
    if (diff.months > 0) {
      parts.add(compact ? '${diff.months}m' : '${diff.months} ${diff.months == 1 ? 'mo' : 'mos'}');
    }
    if (diff.days > 0 || parts.isEmpty) {
      parts.add(compact ? '${diff.days}d' : '${diff.days} ${diff.days == 1 ? 'day' : 'days'}');
    }
    return parts.join(' ');
  }

  /// Returns elapsed warranty progress from 0.0 (just started) to 1.0 (expired).
  static double warrantyProgress({
    required DateTime startDate,
    required DateTime endDate,
    DateTime? referenceNow,
  }) {
    final now = dateOnly(referenceNow ?? DateTime.now());
    final start = dateOnly(startDate);
    final end = dateOnly(endDate);
    final totalDays = end.difference(start).inDays;
    if (totalDays <= 0) return now.isAfter(end) ? 1.0 : 0.0;
    final elapsedDays = now.difference(start).inDays;
    return (elapsedDays / totalDays).clamp(0.0, 1.0);
  }

  /// Formats monetary values cleanly with BDT (৳) default.
  static String formatCurrency(double? amount, {String currency = 'BDT'}) {
    if (amount == null) return '—';
    final symbol = switch (currency) {
      'BDT' => '৳',
      'USD' => '\$',
      'EUR' => '€',
      _ => '$currency ',
    };
    final formatter = NumberFormat('#,##0.##', 'en_US');
    return '$symbol${formatter.format(amount)}';
  }

  /// Sums amounts via integer minor units to prevent floating-point drift.
  static double sumAmounts(Iterable<double?> amounts) {
    var minorUnits = 0;
    for (final value in amounts) {
      if (value == null || !value.isFinite) continue;
      minorUnits += (value * 100).round();
    }
    return minorUnits / 100.0;
  }

  static String formatDate(DateTime date) => DateFormat('dd MMM yyyy').format(date);
}
