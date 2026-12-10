// 테마 토큰이 등록되지 않은 곳에서 밝기에 맞는 기본값으로 떨어지는지(정리 잡 반복 688).
//
// `AppTokens.of`·`HomeTokens.of`는 테마에 토큰이 없으면 밝기를 보고 dark·light를
// 고른다. 테스트가 늘 앱 테마(토큰 등록됨)로만 그려서 `== Brightness.dark`를
// `!=`로 바꿔도 통과했다 - 그러면 토큰 없이 그린 곳(테마를 통째로 바꾼 시트 등)에서
// 다크에 라이트 색이, 라이트에 다크 색이 나온다. `HomeTokens.isDark`도 같다.
//
// 실행: flutter test test/core/shared/theme_tokens_fallback_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_tokens.dart';

void main() {
  Future<BuildContext> contextWith(
      WidgetTester tester, Brightness brightness) async {
    late BuildContext captured;
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(brightness: brightness),
      home: Builder(builder: (context) {
        captured = context;
        return const SizedBox();
      }),
    ));
    return captured;
  }

  testWidgets('토큰이 없으면 다크는 다크 토큰', (tester) async {
    final context = await contextWith(tester, Brightness.dark);
    expect(identical(AppTokens.of(context), AppTokens.dark), isTrue);
    expect(identical(HomeTokens.of(context), HomeTokens.dark), isTrue);
    expect(HomeTokens.isDark(context), isTrue);
  });

  testWidgets('토큰이 없으면 라이트는 라이트 토큰', (tester) async {
    final context = await contextWith(tester, Brightness.light);
    expect(identical(AppTokens.of(context), AppTokens.light), isTrue);
    expect(identical(HomeTokens.of(context), HomeTokens.light), isTrue);
    expect(HomeTokens.isDark(context), isFalse);
  });
}
