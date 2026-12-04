import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../offline/offline_db.dart';

final appLanguageProvider =
    StateNotifierProvider<AppLanguageNotifier, Locale>((ref) {
      return AppLanguageNotifier()..load();
    });

class AppLanguageNotifier extends StateNotifier<Locale> {
  AppLanguageNotifier() : super(const Locale('id'));

  Future<void> load() async {
    final languageCode = await OfflineDb.getLanguageCode();
    if (languageCode == 'id' || languageCode == 'en') {
      state = Locale(languageCode);
    }
  }

  Future<void> setLanguage(String languageCode) async {
    if (languageCode != 'id' && languageCode != 'en') {
      throw ArgumentError.value(languageCode, 'languageCode');
    }
    await OfflineDb.setLanguageCode(languageCode);
    state = Locale(languageCode);
  }
}
