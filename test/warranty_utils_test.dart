import 'package:flutter_test/flutter_test.dart';
import 'package:warranty_vault/core/constants/categories.dart';
import 'package:warranty_vault/core/utils/warranty_utils.dart';

void main() {
  group('WarrantyUtils', () {
    test('computes UPCOMING, ACTIVE, EXPIRING_SOON, and EXPIRED accurately', () {
      final ref = DateTime.utc(2026, 6, 15);

      expect(
        WarrantyUtils.calculateStatus(
          startDate: DateTime.utc(2026, 7, 1),
          endDate: DateTime.utc(2027, 7, 1),
          referenceNow: ref,
        ).status,
        WarrantyStatus.upcoming,
      );

      expect(
        WarrantyUtils.calculateStatus(
          startDate: DateTime.utc(2026, 1, 1),
          endDate: DateTime.utc(2027, 1, 1),
          referenceNow: ref,
        ).status,
        WarrantyStatus.active,
      );

      expect(
        WarrantyUtils.calculateStatus(
          startDate: DateTime.utc(2025, 7, 1),
          endDate: DateTime.utc(2026, 7, 1),
          expiringSoonDays: 30,
          referenceNow: ref,
        ).status,
        WarrantyStatus.expiringSoon,
      );

      expect(
        WarrantyUtils.calculateStatus(
          startDate: DateTime.utc(2025, 1, 1),
          endDate: DateTime.utc(2026, 6, 14),
          referenceNow: ref,
        ).status,
        WarrantyStatus.expired,
      );
    });

    test('clamps leap year and month-end dates properly', () {
      expect(
        WarrantyUtils.addCalendarMonths(DateTime.utc(2024, 1, 31), 1),
        DateTime.utc(2024, 2, 29),
      );
      expect(
        WarrantyUtils.addCalendarMonths(DateTime.utc(2025, 1, 31), 1),
        DateTime.utc(2025, 2, 28),
      );
    });

    test('sums BDT amounts without floating-point drift', () {
      expect(WarrantyUtils.sumAmounts([12999.95, 4500.05, 0.1, 0.2, null]), 17500.3);
      expect(WarrantyUtils.formatCurrency(85500, currency: 'BDT'), '৳85,500');
    });
  });
}
