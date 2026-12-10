// 인터넷이 없을 때 앱 대신 뜨는 화면(정리 잡 반복 401).
//
// 전에는 build 안에서 창을 띄워서, 테마가 바뀔 때마다 build가 다시 돌고 창이
// 하나씩 더 쌓였다. 지금은 화면 상태의 initState에서 한 번만 띄운다. 그
// 고침을 묶는다. '확인'은 앱을 끄므로(exit) 누르지 않는다.
//
// 실행: flutter test test/core/shared/offline_screen_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/widgets/offline_screen.dart';
import 'package:parrokit/core/state/provider/theme_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late ThemeProvider theme;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    theme = ThemeProvider();
  });

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: theme,
      child: const OfflineScreen(),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('연결하라는 창을 하나 띄운다', (tester) async {
    await pump(tester);

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('인터넷 연결 필요'), findsOneWidget);
    expect(find.text('앱을 사용하려면 인터넷에 연결해 주세요.'), findsOneWidget);
    expect(find.widgetWithText(TextButton, '확인'), findsOneWidget);
  });

  testWidgets('창 밖을 눌러도 닫히지 않는다', (tester) async {
    await pump(tester);

    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('테마가 몇 번 바뀌어도 창은 하나다', (tester) async {
    await pump(tester);

    for (final mode in [ThemeMode.dark, ThemeMode.light, ThemeMode.system]) {
      await tester.runAsync(() => theme.setTheme(mode));
      await tester.pumpAndSettle();
    }

    expect(find.byType(AlertDialog), findsOneWidget);
  });

  testWidgets('바꾼 테마를 따른다', (tester) async {
    await pump(tester);
    MaterialApp app() => tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app().themeMode, ThemeMode.system);

    await tester.runAsync(() => theme.setTheme(ThemeMode.dark));
    await tester.pumpAndSettle();

    expect(app().themeMode, ThemeMode.dark);
  });
}
