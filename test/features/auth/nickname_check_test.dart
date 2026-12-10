// 닉네임 중복 확인의 세 갈래가 **한 곳**에 있다(정리 잡 반복 104).
//
// 전에는 이 37줄이 온보딩과 회원가입 두 화면에 똑같이 적혀 있었다. 빈 이름·
// 중복·실패를 어떻게 다룰지가 두 벌이면, 한 곳만 다듬었을 때 **같은 이름을
// 두 화면에서 다르게 판단한다.**
//
// 실행: flutter test test/features/auth/nickname_check_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/utils/nickname_rule.dart';
import 'package:parrokit/features/auth/nickname_check.dart';

void main() {
  test('빈 이름이면 적어 달라고 한다', () async {
    final result = await checkNicknameAvailability(
      nickname: '',
      isAvailable: (_) async => true,
    );

    expect(result.message, nicknameNeededMessage);
    expect(result.available, isFalse);
    // 빈 이름은 '확인했다'로 둔다. 안내가 보여야 하기 때문이다.
    expect(result.checked, isTrue);
  });

  // 묻는 값이 없는데 서버를 부르면 읽기만 버린다.
  test('빈 이름은 서버에 묻지 않는다', () async {
    var asked = 0;
    await checkNicknameAvailability(
      nickname: '',
      isAvailable: (_) async {
        asked++;
        return true;
      },
    );
    expect(asked, 0);
  });

  test('쓸 수 있으면 쓸 수 있다고 한다', () async {
    final result = await checkNicknameAvailability(
      nickname: '춘배',
      isAvailable: (_) async => true,
    );

    expect(result.message, nicknameAvailableMessage);
    expect(result.available, isTrue);
    expect(result.checked, isTrue);
  });

  test('누가 쓰고 있으면 그렇게 한다', () async {
    final result = await checkNicknameAvailability(
      nickname: '춘배',
      isAvailable: (_) async => false,
    );

    expect(result.message, nicknameTakenMessage);
    expect(result.available, isFalse);
    expect(result.checked, isTrue);
  });

  test('물어본 이름을 그대로 넘긴다', () async {
    String? asked;
    await checkNicknameAvailability(
      nickname: '춘배',
      isAvailable: (nickname) async {
        asked = nickname;
        return true;
      },
    );
    expect(asked, '춘배');
  });

  // 앞뒤 빈칸은 이 함수가 뗀다(정리 잡 반복 878). 전에는 두 화면이 저마다 떼서
  // 넘겼고, 화면 쪽 `.trim()`을 빼도 아무것도 안 깨졌다.
  test('앞뒤 빈칸은 떼고 묻고, 빈칸뿐이면 묻지 않는다', () async {
    final asked = <String>[];
    Future<bool> ask(String nickname) async {
      asked.add(nickname);
      return true;
    }

    expect(
        (await checkNicknameAvailability(nickname: ' 춘배 ', isAvailable: ask))
            .available,
        isTrue);
    final blank =
        await checkNicknameAvailability(nickname: '   ', isAvailable: ask);
    expect(blank.message, nicknameNeededMessage);
    expect(asked, ['춘배']);
  });

  // 5차 437: 실패를 '확인했다'로 두면 다음 단추가 열려, 확인하지 못한 이름으로
  // 넘어간다. 안내도 가려졌다.
  test('실패하면 확인하지 않은 것으로 둔다', () async {
    final result = await checkNicknameAvailability(
      nickname: '춘배',
      isAvailable: (_) async => throw Exception('network'),
    );

    expect(result.message, nicknameCheckFailedMessage);
    expect(result.available, isFalse);
    expect(result.checked, isFalse);
  });

  group('손으로 적어 둔 곳이 없다', () {
    String code(String path) => File(path)
        .readAsLinesSync()
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');

    // 자리를 이름으로 적으면 목록 밖에 거리가 남아도 통과한다(반복 101).
    // 세 갈래를 다 들고 있는 파일을 lib 전체에서 센다.
    test('세 갈래를 다 다루는 곳이 lib 전체에 한 곳뿐이다', () {
      final owners = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          // 글귀를 **선언**하는 자리는 뺀다. 거기 다 있는 것이 맞다.
          .where(
              (file) => file.path != 'lib/core/shared/utils/nickname_rule.dart')
          .where((file) {
            final source = code(file.path);
            return source.contains('nicknameTakenMessage') &&
                source.contains('nicknameCheckFailedMessage');
          })
          .map((file) => file.path)
          .toList();
      expect(owners, ['lib/features/auth/nickname_check.dart']);
    });

    test('두 화면이 공용 함수를 부른다', () {
      for (final path in [
        'lib/features/auth/onboarding/onboarding_screen.dart',
        'lib/features/auth/sign-up/sign_up_screen.dart',
      ]) {
        final source = code(path);
        expect(source, contains('checkNicknameAvailability('), reason: path);
        // 갈래를 다시 적어 두면 안 된다.
        expect(source, isNot(contains('nicknameTakenMessage')), reason: path);
      }
    });

    // 상태를 옮기는 일은 화면 몫이다. 공용 함수가 mounted를 알 수 없으므로,
    // 두 화면에 그 검사가 남아 있어야 한다.
    test('두 화면이 mounted를 본다', () {
      for (final path in [
        'lib/features/auth/onboarding/onboarding_screen.dart',
        'lib/features/auth/sign-up/sign_up_screen.dart',
      ]) {
        final source = code(path);
        final at = source.indexOf('checkNicknameAvailability(');
        expect(at, greaterThan(0), reason: path);
        final after = source.substring(at);
        expect(after, contains('if (!mounted) return;'), reason: path);
        expect(after.indexOf('if (!mounted) return;'),
            lessThan(after.indexOf('setState(')),
            reason: path);
      }
    });
  });
}
