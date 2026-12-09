// 앱 테마(시스템·라이트·다크)를 들고 저장한다.
//
// 저장은 예전처럼 'themeMode' 키에 ThemeMode의 번호를 적는다. 예전에 저장한
// 값을 그대로 읽어야 하므로 키와 값의 모양은 바꾸지 않는다.

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:parrokit/core/shared/utils/app_logger.dart';

/// 저장 키. 예전 값과 같아야 한다.
const String themeModePrefKey = 'themeMode';

/// 저장된 번호를 ThemeMode로 읽는다. 모르는 번호면 시스템을 따른다(5차 373).
///
/// 전에는 `ThemeMode.values[번호]`라 번호가 범위를 벗어나면 앱이 켜지다 말고
/// 멈출 수 있었다(값이 깨졌거나 앞으로 모드가 줄어드는 경우).
ThemeMode themeModeFromPref(int? stored) {
  if (stored == null || stored < 0 || stored >= ThemeMode.values.length) {
    return ThemeMode.system;
  }
  return ThemeMode.values[stored];
}

/// 글자 크기 고르기(더보기 > 앱, 2026-12-09 사용자 요청).
///
/// 번호가 저장되므로 순서를 바꾸지 않는다. 새 것은 뒤에 붙인다.
enum AppTextSize { system, small, normal, large }

/// 글자 크기 저장 키.
const String textSizePrefKey = 'textSize';

/// 기기 글자 크기를 따를 때의 아래·위 한계. 아이폰 손쉬운 사용의 큰 글자는
/// 세 배 넘게 커지는데, 그만큼 키우면 버튼과 카드가 무너져서 1.3배에서 멈춘다
/// (사용자 요청: 너무 큰 것까지는 가지 않게).
const double minAppTextScale = 0.85;
const double maxAppTextScale = 1.3;

/// 고른 크기의 배율. [AppTextSize.system]은 기기 값을 쓰므로 null이다.
double? appTextScaleOf(AppTextSize size) => switch (size) {
      AppTextSize.system => null,
      AppTextSize.small => 0.9,
      AppTextSize.normal => 1.0,
      AppTextSize.large => 1.15,
    };

/// 앱 전체에 쓸 글자 배율. 기기 값을 따를 때도 한계 안으로 묶는다.
TextScaler appTextScaler(AppTextSize size, TextScaler system) {
  final fixed = appTextScaleOf(size);
  if (fixed != null) return TextScaler.linear(fixed);
  return system.clamp(
    minScaleFactor: minAppTextScale,
    maxScaleFactor: maxAppTextScale,
  );
}

/// 저장된 번호를 글자 크기로 읽는다. 없거나 모르는 번호면 기기를 따른다.
AppTextSize textSizeFromPref(int? stored) {
  if (stored == null || stored < 0 || stored >= AppTextSize.values.length) {
    return AppTextSize.system;
  }
  return AppTextSize.values[stored];
}

class ThemeProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;

  AppTextSize _textSize = AppTextSize.system;
  AppTextSize get textSize => _textSize;

  Future<void> loadTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _themeMode = themeModeFromPref(prefs.getInt(themeModePrefKey));
      _textSize = textSizeFromPref(prefs.getInt(textSizePrefKey));
    } catch (error) {
      // 못 읽으면 시스템 테마로 둔다. 테마 하나 때문에 앱이 안 켜지면 안 된다.
      AppLogger.w('[Theme] 테마를 읽지 못했어요: $error');
      _themeMode = ThemeMode.system;
      _textSize = AppTextSize.system;
    }
    notifyListeners();
  }

  Future<void> setTextSize(AppTextSize size) async {
    _textSize = size;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(textSizePrefKey, size.index);
    } catch (error) {
      AppLogger.w('[Theme] 글자 크기를 저장하지 못했어요: $error');
    }
  }

  Future<void> setTheme(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(themeModePrefKey, mode.index);
    } catch (error) {
      // 이번 실행에는 바뀐 테마를 쓰고, 다음에 다시 저장해 본다.
      AppLogger.w('[Theme] 테마를 저장하지 못했어요: $error');
    }
  }
}
