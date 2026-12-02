import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/app/router/app_router.dart';

void main() {
  String? go(String location,
          {bool loggedIn = true, bool hasNickname = true}) =>
      authRedirectFor(
          location: location, loggedIn: loggedIn, hasNickname: hasNickname);

  group('로그인 전', () {
    test('앱 화면은 로그인 화면으로 보낸다', () {
      expect(go('/dashboard', loggedIn: false), '/auth/sign-in');
      expect(go('/community', loggedIn: false), '/auth/sign-in');
      expect(go('/onboarding', loggedIn: false), '/auth/sign-in');
    });

    test('로그인·가입·소개 화면은 그대로 둔다', () {
      expect(go('/auth/sign-in', loggedIn: false), isNull);
      expect(go('/auth/sign-up', loggedIn: false), isNull);
      expect(go('/intro', loggedIn: false), isNull);
    });

    test("'/auth'만 치면 로그인 화면으로", () {
      expect(go('/auth', loggedIn: false), '/auth/sign-in');
    });
  });

  group('로그인했는데 닉네임이 없을 때', () {
    test('어디로 가든 온보딩으로 보낸다(로그인 화면 포함)', () {
      expect(go('/dashboard', hasNickname: false), '/onboarding');
      expect(go('/auth/sign-in', hasNickname: false), '/onboarding');
      expect(go('/community', hasNickname: false), '/onboarding');
    });

    test('온보딩 화면은 그대로 둔다', () {
      expect(go('/onboarding', hasNickname: false), isNull);
    });
  });

  group('로그인하고 닉네임도 있을 때', () {
    test('온보딩·로그인 화면에 있으면 홈으로', () {
      expect(go('/onboarding'), '/dashboard');
      expect(go('/auth/sign-in'), '/dashboard');
      expect(go('/auth'), '/dashboard');
    });

    test('앱 화면은 그대로 둔다(쿼리가 있어도)', () {
      expect(go('/dashboard'), isNull);
      expect(go('/collection/clips/play?clipId=3'), isNull);
    });
  });

  test("'/'는 늘 홈으로", () {
    expect(go('/'), '/dashboard');
    expect(go('/', loggedIn: false), '/dashboard');
  });

  // 로그인 화면 전체 길을 한 곳에서 꺼낸다(정리 잡 반복 321).
  group('로그인 화면 길(반복 321)', () {
    test('전과 같은 /auth/sign-in이다', () {
      expect(AppRoutes.signInFullPath, '/auth/sign-in');
    });

    test('길을 따로 지어 붙이는 곳이 없다', () {
      final owners = <String>[];
      for (final file in Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))) {
        final code = file.readAsStringSync();
        if (code.contains(r"${AppRoutes.authPath}/${AppRoutes.signInPath}") ||
            code.contains("'/auth/sign-in'")) {
          owners.add(file.path);
        }
      }
      expect(owners, isEmpty);
      final router =
          File('lib/core/app/router/app_router.dart').readAsStringSync();
      expect('AppRoutes.signInFullPath'.allMatches(router).length, 3);
      expect(
          File('lib/features/settings/more/presentation/sections/logout_section.dart')
              .readAsStringSync(),
          contains('context.go(AppRoutes.signInFullPath)'));
    });
  });
}
