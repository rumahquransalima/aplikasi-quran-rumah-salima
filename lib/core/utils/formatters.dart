/// Pemformat tanggal & angka berbahasa Indonesia tanpa bergantung pada data
/// locale `intl` tambahan, sehingga tetap aman dipakai di widget test.
abstract final class AppFormatters {
  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static const List<String> _longMonths = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static String shortDate(DateTime date) =>
      '${date.day} ${_shortMonths[date.month - 1]} ${date.year}';

  static String longDate(DateTime date) =>
      '${date.day} ${_longMonths[date.month - 1]} ${date.year}';

  static String monthLabel(DateTime date) =>
      '${_shortMonths[date.month - 1]} ${date.year}';

  /// Nama bulan pendek untuk sumbu grafik di layar sempit.
  static String shortMonthLabel(DateTime date) => _shortMonths[date.month - 1];

  /// Rentang bulan ringkas, mis. `Jun–Nov 2026` atau `Nov 2026–Apr 2027`.
  static String monthSpanLabel(DateTime start, DateTime end) {
    final startLabel = shortMonthLabel(start);
    final endLabel = shortMonthLabel(end);
    if (start.year != end.year) {
      return '$startLabel ${start.year}–$endLabel ${end.year}';
    }
    if (start.month == end.month) {
      return '$startLabel ${start.year}';
    }
    return '$startLabel–$endLabel ${end.year}';
  }

  /// Format ISO (yyyy-MM-dd) yang dipakai kolom `date` Supabase.
  static String isoDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  static String time(DateTime date) {
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  static String shortDateTime(DateTime date) =>
      '${shortDate(date)}, ${time(date)}';

  static String score(double? value) {
    if (value == null) {
      return '-';
    }
    final rounded = value.toStringAsFixed(2);
    return rounded.endsWith('.00')
        ? rounded.substring(0, rounded.length - 3)
        : rounded;
  }
}
