import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Cubit untuk bahasa aplikasi (Indonesia / English).
/// Pilihan disimpan di SharedPreferences.
class LanguageCubit extends Cubit<Locale> {
  LanguageCubit._() : super(const Locale('id'));

  /// Satu instance untuk seluruh aplikasi (dipasang lewat BlocProvider di main.dart).
  static final LanguageCubit instance = LanguageCubit._();

  static const _storageKey = 'trashwise_language';

  bool get isEnglish => state.languageCode == 'en';

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    emit(Locale(prefs.getString(_storageKey) == 'en' ? 'en' : 'id'));
  }

  Future<void> setLanguage(String languageCode) async {
    if (languageCode != 'id' && languageCode != 'en') return;
    emit(Locale(languageCode));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, languageCode);
  }
}
