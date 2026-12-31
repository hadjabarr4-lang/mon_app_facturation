import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LangueService {
  static const String _cle = 'langue';

  static final ValueNotifier<Locale> localeNotifier =
      ValueNotifier(const Locale('fr'));

  static Locale get locale => localeNotifier.value;

  static Future<void> chargerLangue() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_cle) ?? 'fr';
    localeNotifier.value = Locale(code);
  }

  static Future<void> changerLangue(String code) async {
    localeNotifier.value = Locale(code);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cle, code);
  }

  static bool get estFrancais => locale.languageCode == 'fr';
}