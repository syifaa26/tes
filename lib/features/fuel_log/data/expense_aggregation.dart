import 'fuel_log.dart';

abstract final class ExpenseAggregation {
  static Map<String, int> groups(List<FuelLog> logs, {required bool byFuel}) {
    final groups = <String, int>{};
    for (final log in logs) {
      final name = byFuel
          ? (log.fuelType?.trim() ?? '')
          : log.plateNumber.trim();
      final key = name.isEmpty ? 'Tidak disebutkan' : name;
      groups[key] = (groups[key] ?? 0) + log.totalCostRupiah;
    }
    return groups;
  }

  static List<int> daily(List<FuelLog> logs, DateTime month) {
    final days = DateTime(month.year, month.month + 1, 0).day;
    final amounts = List<int>.filled(days, 0);
    for (final log in logs) {
      final date = DateTime.tryParse(log.filledOn);
      if (date != null &&
          date.year == month.year &&
          date.month == month.month) {
        amounts[date.day - 1] += log.totalCostRupiah;
      }
    }
    return amounts;
  }
}
