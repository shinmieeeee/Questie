import 'package:flutter/material.dart';
import '../services/supabase_service.dart';
import 'app_colors.dart';

TextStyle get h1 => TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: ink);
TextStyle get b1 => TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: ink);
TextStyle get s1 => TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: sub);

const List<String> months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

String fmt(DateTime d) => '${months[d.month - 1]} ${d.day}, ${d.year}';
DateTime day(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime pd(dynamic s) => day(DateTime.parse(s as String));
String ds(DateTime d) => d.toIso8601String().substring(0, 10);

String rel(DateTime d) {
  final n = day(d).difference(app.today).inDays;
  if (n < 0) return 'Overdue';
  if (n == 0) return 'Today';
  if (n == 1) return 'Tomorrow';
  return '${months[d.month - 1]} ${d.day}';
}

class AppTheme {
  static ThemeData build(Brightness b) => ThemeData(
    useMaterial3: true,
    brightness: b,
    scaffoldBackgroundColor: bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: pr,
      brightness: b,
      surface: bg,
    ),
  );
}