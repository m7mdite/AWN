const List<String> _arDays = [
  'الإثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

DateTime? parseServerDate(String? s) {
  if (s == null || s.isEmpty) return null;
  return DateTime.tryParse(s)?.toLocal();
}

String formatDateAr(DateTime d) =>
    '${_arDays[d.weekday - 1]} ${d.day}/${d.month}/${d.year}';

String formatTimeAr(DateTime d) {
  final h12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final m = d.minute.toString().padLeft(2, '0');
  final p = d.hour < 12 ? 'ص' : 'م';
  return '$h12:$m $p';
}

String formatDateTimeAr(DateTime d) =>
    '${formatDateAr(d)} - ${formatTimeAr(d)}';

String formatShortDateTimeAr(DateTime d) =>
    '${d.day}/${d.month} - ${formatTimeAr(d)}';
