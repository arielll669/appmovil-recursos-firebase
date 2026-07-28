import 'package:flutter/material.dart';

String formatHora(int timestamp) {
  final d = DateTime.fromMillisecondsSinceEpoch(timestamp);
  final h = d.hour.toString().padLeft(2, '0');
  final m = d.minute.toString().padLeft(2, '0');
  return '$h:$m';
}

String inicialDe(String nombre) {
  final limpio = nombre.trim();
  return limpio.isEmpty ? '?' : limpio[limpio.length - 1];
}

const _avatarPalette = [
  Color(0xFFEF9A9A),
  Color(0xFF90CAF9),
  Color(0xFFA5D6A7),
  Color(0xFFFFCC80),
  Color(0xFFCE93D8),
];

Color avatarColorFor(String id) {
  final index = id.hashCode.abs() % _avatarPalette.length;
  return _avatarPalette[index];
}
