// 이메일·비밀번호 칸 검사가 **한 곳**에 있다(정리 잡 반복 113).
//
// 전에는 이메일 검사 여섯 줄이 세 화면(로그인·가입·비밀번호 찾기)에, 비밀번호
// 검사가 두 화면(로그인·가입)에 **글자까지 같게** 있었다. 한 곳만 다듬으면 그
// 화면만 다른 말로 막는다 — **5차 415가 바로 그 결함이었다**(같은 화면 안에서도
// 서버 응답을 옮긴 말과 칸 아래 말이 달랐다).
//
// 실행: flutter test test/features/auth/auth_field_error_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/auth/auth_input_text.dart';

void main() {
  group('이메일 칸', () {
    test('비어 있으면 적어 달라고 한다', () {
      expect(emailFieldError(null), emailNeededMessage);
      expect(emailFieldError(''), emailNeededMessage);
      // 공백만 적은 것도 빈 것으로 본다.
      expect(emailFieldError('   '), emailNeededMessage);
    });

    test('@가 없으면 모양이 아니라고 한다', () {
      expect(emailFieldError('parrokit'), emailInvalidMessage);
      expect(emailFieldError('parrokit.com'), emailInvalidMessage);
    });

    test('@가 있으면 통과시킨다', () {
      expect(emailFieldError('a@b.com'), isNull);
    });

    // 지금 동작을 그대로 적어 둔다: 비어 있는지는 `trim()`으로 보지만 `@`는
    // 다듬지 않은 값에서 본다. 그래서 공백이 섞인 것도 지나간다. 서버가
    // invalid-email로 거절하면 그때 토스트로 알린다.
    test('공백이 섞여도 @만 있으면 지나간다', () {
      expect(emailFieldError('  a@b.com  '), isNull);
      expect(emailFieldError(' @ '), isNull);
    });
  });

  group('비밀번호 칸', () {
    test('비어 있으면 적어 달라고 한다', () {
      expect(passwordFieldError(null), passwordNeededMessage);
      expect(passwordFieldError(''), passwordNeededMessage);
    });

    // 공백도 비밀번호의 일부다. 이메일과 달리 trim하지 않는다.
    test('공백만 적은 것은 빈 것으로 보지 않는다', () {
      expect(passwordFieldError('      '), isNull,
          reason: '여섯 칸이면 길이는 맞다');
      expect(passwordFieldError('  '), passwordShortMessage);
    });

    test('짧으면 길이를 알려 준다', () {
      expect(passwordFieldError('a' * (passwordMinLength - 1)),
          passwordShortMessage);
      expect(passwordFieldError('a' * passwordMinLength), isNull);
    });

    // 검사와 말이 어긋나면 '6자 이상'이라 적고 7자를 요구할 수 있다.
    test('말에 적힌 숫자가 검사하는 숫자다', () {
      expect(passwordShortMessage, contains('$passwordMinLength자'));
      // 서버(Firebase Auth)도 6자 아래를 weak-password로 거절한다.
      expect(passwordMinLength, 6);
    });
  });

  group('손으로 적어 둔 곳이 없다', () {
    String code(String path) => File(path)
        .readAsLinesSync()
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');

    // 자리를 이름으로 적지 않고 **범위로** 본다(반복 101). 범위는 인증 화면
    // 전체다.
    test('인증 화면 어디에도 검사를 손으로 적지 않는다', () {
      final offenders = Directory('lib/features/auth')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          // 검사를 **담은** 자리는 뺀다. 거기 있는 것이 맞다.
          .where((file) => file.path != 'lib/features/auth/auth_input_text.dart')
          .where((file) {
            final source = code(file.path);
            return source.contains("!value.contains('@')") ||
                source.contains('value.length < $passwordMinLength');
          })
          .map((file) => file.path)
          .toList();
      expect(offenders, isEmpty);
    });

    test('세 화면이 공용 검사를 쓴다', () {
      final uses = {
        'lib/features/auth/sign-up/sign_up_screen.dart': 1,
        'lib/features/auth/sign-in/sign_in_screen.dart': 1,
        'lib/features/auth/find-pw/find_pw_screen.dart': 1,
      };
      uses.forEach((path, count) {
        final source = code(path);
        expect('validator: emailFieldError,'.allMatches(source).length, count,
            reason: path);
      });
      // 비밀번호 칸은 로그인·가입 둘에만 있다.
      for (final path in [
        'lib/features/auth/sign-up/sign_up_screen.dart',
        'lib/features/auth/sign-in/sign_in_screen.dart',
      ]) {
        expect(code(path), contains('validator: passwordFieldError,'),
            reason: path);
      }
    });
  });
}
