// 테마를 읽거나 적지 못할 때(정리 잡 반복 532).
//
// 읽기·적기·모르는 번호는 `theme_provider_test`가 본다. 남은 것은 실패:
// - 못 읽으면 시스템 테마로 두고 넘어진다고 앱이 안 켜지면 안 된다(그래도
//   한 번 알린다)
// - 못 적어도 이번 실행에는 바꾼 테마를 쓴다(화면은 바로 바뀐다)
// 기기 저장소 채널을 가짜로 두고 터뜨린다. 이 파일은 따로 도는 isolate라
// SharedPreferences를 처음 여는 것이 여기다.
//
// 실행: flutter test test/core/state/theme_provider_failure_test.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/state/provider/theme_provider.dart';

const _prefs = MethodChannel('plugins.flutter.io/shared_preferences');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late Set<String> failing;
  late List<String> calls;

  setUp(() {
    failing = {};
    calls = [];
    messenger.setMockMethodCallHandler(_prefs, (call) async {
      calls.add(call.method);
      if (failing.contains(call.method)) {
        throw PlatformException(code: 'disk');
      }
      if (call.method == 'getAll') return <String, Object>{};
      return true;
    });
  });
  tearDown(() => messenger.setMockMethodCallHandler(_prefs, null));

  test('못 읽으면 시스템 테마로 두고 알린다', () async {
    failing.add('getAll');
    final theme = ThemeProvider()..setTheme(ThemeMode.dark);
    await pumpEventQueue();
    var heard = 0;
    theme.addListener(() => heard++);
    await theme.loadTheme();
    expect(theme.themeMode, ThemeMode.system);
    expect(heard, 1);
  });

  test('못 적어도 이번 실행에는 바꾼 테마를 쓴다', () async {
    failing.add('setInt');
    final theme = ThemeProvider();
    var heard = 0;
    theme.addListener(() => heard++);
    await theme.setTheme(ThemeMode.light);
    expect(theme.themeMode, ThemeMode.light);
    expect(heard, 1);
    expect(calls, contains('setInt'), reason: '적으려고는 했다');
  });
}
