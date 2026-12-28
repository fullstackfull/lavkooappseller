import 'package:flutter/widgets.dart';

/// One way out of the "more" page: its sign, its word in the language of the reader and where it leads.
class WayOfTheApp {
  const WayOfTheApp(
      {required this.icon, required this.word, required this.onTap});

  final IconData icon;
  final String word;
  final VoidCallback onTap;

  bool isMeantBy(String typed) =>
      word.toLowerCase().contains(typed.trim().toLowerCase());
}
