import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Cubit untuk mode tampilan aplikasi: terang, gelap, atau ikut sistem.
/// Pilihan disimpan di SharedPreferences supaya tetap sama saat app dibuka lagi.
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit._() : super(ThemeMode.light);

  /// Satu instance untuk seluruh aplikasi (dipasang lewat BlocProvider di main.dart).
  static final ThemeCubit instance = ThemeCubit._();

  static const _storageKey = 'trashwise_theme_mode';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_storageKey);
    emit(switch (saved) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    });
  }

  Future<void> setMode(ThemeMode mode) async {
    emit(mode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, mode.name);
  }

  /// Ganti cepat antara terang dan gelap.
  Future<void> toggle() =>
      setMode(state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
}
