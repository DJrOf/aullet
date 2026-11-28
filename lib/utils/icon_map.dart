import 'package:flutter/material.dart';

/// Associa il nome icona salvato nel DB all'[IconData] Material corrispondente.
const Map<String, IconData> iconMap = {
  'local_hospital': Icons.local_hospital,
  'fastfood': Icons.fastfood,
  'checkroom': Icons.checkroom,
  'directions_bus': Icons.directions_bus,
  'directions_car': Icons.directions_car,
  'store': Icons.store,
  'home': Icons.home,
  'clean_hands': Icons.clean_hands,
  'sports_soccer': Icons.sports_soccer,
  'card_giftcard': Icons.card_giftcard,
  'restaurant': Icons.restaurant,
  'movie': Icons.movie,
};

IconData iconFromName(String? name) {
  if (name == null) return Icons.category;
  return iconMap[name] ?? Icons.category;
}
