import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ThemeController extends GetxController {
  static const String _key = 'theme_mode';
  final GetStorage _box = GetStorage();

  final Rx<ThemeMode> themeMode = ThemeMode.light.obs;

  @override
  void onInit() {
    super.onInit();
    final String? stored = _box.read<String>(_key);
    if (stored == 'dark') themeMode.value = ThemeMode.dark;
    if (stored == 'system') themeMode.value = ThemeMode.system;
  }

  void toggleTheme() {
    if (themeMode.value == ThemeMode.light) {
      setTheme(ThemeMode.dark);
    } else {
      setTheme(ThemeMode.light);
    }
  }

  void setTheme(ThemeMode mode) {
    themeMode.value = mode;
    final String persisted = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
      _ => 'light',
    };
    _box.write(_key, persisted);
  }
}


