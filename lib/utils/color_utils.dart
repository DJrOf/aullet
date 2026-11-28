import 'package:flutter/material.dart';

/// Converte una stringa esadecimale "AARRGGBB" o "RRGGBB" in un Color
Color parseHexColor(String hexString) {
  final buffer = StringBuffer();
  final cleaned = hexString.replaceFirst('#', '');
  if (cleaned.length == 6) buffer.write('FF');
  buffer.write(cleaned);
  return Color(int.parse(buffer.toString(), radix: 16));
}
