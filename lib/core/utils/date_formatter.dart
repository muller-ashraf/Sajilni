/// Shared date formatting utilities (framework-independent).
abstract final class DateFormatter {
  /// Formats [date] as `YYYY-MM-DD` for PostgreSQL `date` columns and day keys.
  static String toIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
