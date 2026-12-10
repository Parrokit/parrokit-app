// 예외 글을 **보여 줄지 가리는 판단이 두 곳**에 있다(정리 잡 반복 133).
//
// | 자리 | 규칙 |
// | --- | --- |
// | `userErrorMessage` | 한글 있고, `/` 없고, 80자 이하면 **보여 준다** |
// | `backupFailureMessage`의 `_isUserFacingMessage` | 한글 있고, 60자 이하고,
// | | `/ \ { } < > ( ) [ ] ' "`와 `Exception`·`Error`·`null`이 없으면 보여 준다 |
//
// 둘은 **같은 판단을 다르게** 한다. 백업 쪽이 더 엄하다. 그래서 같은 예외가
// **한 길에서는 보이고 다른 길에서는 가려질 수 있다.**
//
// **맞추지 않았다** — 맞추면 지금 보이던 말이 가려지거나(80 → 60자) 가려졌던
// 말이 보이게 되어(괄호·`Error` 검사) **사람이 보는 글이 달라진다.** 대신
// 둘의 관계를 여기 못 박는다: **엄한 쪽이 받는 글은 느슨한 쪽도 받는다.**
// 그 관계가 깨지면 백업 화면이 `userErrorMessage`보다 더 많은 글을 보여 주게
// 된다.
//
// 실행: flutter test test/qa/shown_exception_rule_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/utils/user_error_message.dart';
import 'package:parrokit/features/settings/more/presentation/widgets/backup_progress_dialog.dart';

/// 백업 쪽이 그 글을 **그대로 보여 줬나**.
bool _backupShows(String message) =>
    backupFailureMessage(Exception(message),
        type: BackupDialogType.backup) ==
    message;

/// `userErrorMessage`가 그 글을 **그대로 보여 줬나**.
bool _commonShows(String message) =>
    userErrorMessage(Exception(message), fallback: '대신 쓰는 말') == message;

void main() {
  group('두 판단이 같게 보는 것', () {
    const shown = [
      '파일을 저장하지 못했어요.',
      '백업 파일이 아니에요.',
      '저장 공간이 모자라요.',
    ];

    test('앱이 적은 짧은 한국어는 둘 다 보여 준다', () {
      for (final message in shown) {
        expect(_backupShows(message), isTrue, reason: message);
        expect(_commonShows(message), isTrue, reason: message);
      }
    });

    test('영어 원문은 둘 다 가린다', () {
      for (final message in ['disk full', 'FormatException: bad zip']) {
        expect(_backupShows(message), isFalse, reason: message);
        expect(_commonShows(message), isFalse, reason: message);
      }
    });

    test('경로가 섞인 글은 둘 다 가린다', () {
      const message = '/tmp/backup.zip 을 열지 못했어요.';
      expect(_backupShows(message), isFalse);
      expect(_commonShows(message), isFalse);
    });
  });

  group('두 판단이 다르게 보는 것 — 지금 동작을 적어 둔다', () {
    // 61~80자: 공용 쪽은 보여 주고 백업 쪽은 가린다.
    test('예순 자를 넘는 한국어는 백업만 가린다', () {
      final message = '${'가' * 65}.';
      expect(message.length, inInclusiveRange(61, 80));
      expect(_commonShows(message), isTrue, reason: '공용 쪽은 80자까지 보여 준다');
      expect(_backupShows(message), isFalse, reason: '백업 쪽은 60자까지다');
    });

    // 괄호가 섞인 한국어: 공용 쪽은 보여 주고 백업 쪽은 가린다.
    test('괄호가 섞인 한국어는 백업만 가린다', () {
      const message = '백업(이전 판)을 열지 못했어요.';
      expect(_commonShows(message), isTrue);
      expect(_backupShows(message), isFalse);
    });
  });

  // 이것이 이 테스트의 핵심이다. 백업 쪽이 느슨해지면(또는 공용 쪽이
  // 엄해지면) 여기서 깨진다.
  test('엄한 쪽이 받는 글은 느슨한 쪽도 받는다', () {
    final samples = <String>[
      '파일을 저장하지 못했어요.',
      '백업 파일이 아니에요.',
      '저장 공간이 모자라요.',
      '내 파일만 다룰 수 있어요.',
      '로그인이 필요해요.',
      '${'가' * 59}.',
      '${'가' * 65}.',
      '백업(이전 판)을 열지 못했어요.',
      'disk full',
      '/tmp/a.zip 을 열지 못했어요.',
      'Exception 이 떴어요.',
      '',
    ];
    for (final message in samples) {
      if (_backupShows(message)) {
        expect(_commonShows(message), isTrue,
            reason: '백업은 보여 주는데 공용은 가린다: $message');
      }
    }
  });

  // 판단이 **둘뿐인지** 본다. 셋째가 생기면 또 갈라진다.
  test('보여 줄지 가리는 판단이 두 곳뿐이다', () {
    final owners = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where((file) {
          final source = file
              .readAsLinesSync()
              .where((line) => !line.trimLeft().startsWith('//'))
              .join('\n');
          // '한글이 있나'를 보고 글을 가리는 자리.
          return source.contains(r"RegExp(r'[가-힣]').hasMatch");
        })
        .map((file) => file.path)
        .toList()
      ..sort();
    expect(owners, [
      'lib/core/shared/utils/user_error_message.dart',
      'lib/features/settings/more/presentation/widgets/backup_progress_dialog.dart',
    ]);
  });
}
