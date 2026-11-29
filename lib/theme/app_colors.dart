import 'package:flutter/material.dart';
import '../services/supabase_service.dart';

bool get dk => app.dark;

Color get bg => dk ? const Color(0xFF1D1726) : const Color(0xFFFAF8F3);
Color get card => dk ? const Color(0xFF2A2236) : Colors.white;
Color get ink => dk ? const Color(0xFFEADCFF) : const Color(0xFF4B2D67);
Color get sub => dk ? const Color(0xFFB9A3D6) : const Color(0xFF7A5C9A);
Color get soft => dk ? const Color(0xFF3A2D4D) : const Color(0xFFECE3F7);
Color get soft2 => dk ? const Color(0xFF45345A) : const Color(0xFFE2D4F2);
Color get line => dk ? const Color(0xFF3D3050) : const Color(0xFFEADFF0);

const Color pr = Color(0xFF8B62B0);
const Color pr2 = Color(0xFFA47CC6);

const List<Color> palette = [
  Color(0xFFB18FD6),
  Color(0xFFE08FB0),
  Color(0xFFF2B27A),
  Color(0xFF9CCB7E),
  Color(0xFF8FB5C9),
  Color(0xFFA8D8F0),
];