import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

final appearanceMode = ValueNotifier<ThemeMode>(ThemeMode.dark);
final appearanceAccent = ValueNotifier<Color>(const Color(0xff693de2));
Future<void> loadAppearance() async {
  final p = await SharedPreferences.getInstance();
  final n = p.getInt('v3_theme');
  if (n != null && n >= 0 && n < ThemeMode.values.length) {
    appearanceMode.value = ThemeMode.values[n];
  }
  final a = p.getInt('v3_accent');
  if (a != null) appearanceAccent.value = Color(a);
}

Future<void> setAppearance(ThemeMode value) async {
  appearanceMode.value = value;
  final p = await SharedPreferences.getInstance();
  await p.setInt('v3_theme', value.index);
}

Future<void> setAccent(Color value) async {
  appearanceAccent.value = value;
  final p = await SharedPreferences.getInstance();
  await p.setInt('v3_accent', value.toARGB32());
}
