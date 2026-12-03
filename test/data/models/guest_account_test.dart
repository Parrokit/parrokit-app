// 로그인 안 한 사람의 계정 id와 '서버에 둘까' 판단(정리 잡 반복 125).
//
// `'guest'`가 **열네 파일에 서른세 번** 적혀 있었다. 저장소 키에 그대로
// 들어가므로(`parrokit.my_words.v1.guest`) 바꾸면 그 기기에 쌓인 것을 못
// 찾는다. '서버에 둘까' 판단은 두 저장소에 따로 적혀 있었다 — 한 곳만
// `guest` 검사를 빠뜨리면 **로그인 안 한 사람의 것을 서버에 쓰려 한다.**
//
// 실행: flutter test test/data/models/guest_account_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/my_sentence_store.dart';
import 'package:parrokit/core/content/my_word_store.dart';
import 'package:parrokit/data/models/user.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // 이 값이 바뀌면 기기에 쌓인 것을 못 찾는다.
  test('손님 계정 이름은 guest 그대로다', () {
    expect(guestAccountId, 'guest');
  });

  group('서버에 둘까', () {
    test('로그인한 계정은 서버에 둔다', () {
      expect(isCloudAccountId('uid-1'), isTrue);
    });

    test('손님과 빈 글은 기기에 둔다', () {
      expect(isCloudAccountId(guestAccountId), isFalse);
      expect(isCloudAccountId(''), isFalse);
    });

    // 지금 동작을 적어 둔다: 공백만 있는 id는 **서버 쪽으로 본다**(trim을 하지
    // 않는다). 실제로 오지 않는 값이지만, 다듬기 시작하면 판단이 달라지는
    // 자리가 생긴다(`share_my_sentence_sheet`는 다듬는다).
    test('공백만 있는 id는 다듬지 않는다', () {
      expect(isCloudAccountId('   '), isTrue);
    });
  });

  // 판단이 실제로 저장 자리를 가른다. 손님 것은 서버 저장소가 끼워져 있어도
  // 기기에 남아야 한다.
  group('저장소가 그 판단을 쓴다', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
      MyWordStore.cloud = null;
      MySentenceStore.cloud = null;
    });

    test('손님 낱말은 기기에 남는다', () async {
      await MyWordStore.add(guestAccountId, language: '영어', word: 'guestword');
      expect((await MyWordStore.loadFor(guestAccountId, '영어')).single.word,
          'guestword');
    });

    test('손님 문장도 기기에 남는다', () async {
      await MySentenceStore.add(guestAccountId,
          language: '영어', text: 'guest sentence');
      expect((await MySentenceStore.load(guestAccountId)).single.text,
          'guest sentence');
    });
  });

  group('손으로 적어 둔 곳이 없다', () {
    String code(String path) => File(path)
        .readAsLinesSync()
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');

    // 판단을 두는 곳은 한 곳이다. 자리를 이름으로 적지 않고 **범위로**
    // 본다(반복 101).
    test('판단이 lib 전체에 한 곳뿐이다', () {
      final owners = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) => code(file.path)
              .contains("accountId.isNotEmpty && accountId != 'guest'"))
          .map((file) => file.path)
          .toList();
      expect(owners, isEmpty, reason: '손으로 적은 판단이 남아 있다');
    });

    // 반복 408부터 화면도 글자 대신 `guestAccountId`를 쓴다. 꼴(빈 글 검사·
    // 다듬기)은 그대로 두고 **글자만** 바꿨다 - 꼴을 맞추면 동작이 바뀐다.
    // 남은 곳은 커밋 안 한 작업이 있거나 다음 조각인 파일이다. 옮기면 뺀다.
    test('손님 이름을 글자로 적는 곳은 아직 못 옮긴 곳뿐이다', () {
      const notYetMoved = {
        // 다음 조각
        'bootstrap.dart',
        'backup_service.dart',
        'local_notification_service.dart',
        // 커뮤니티 조회 기록 키(`viewed_${userId ?? "guest"}_…`)
        'user_action_usecases.dart',
        // 커밋 안 한 작업이 있는 파일
        'character_dashboard_screen.dart',
        'stage_preview_screen.dart',
        'collection_shell_screen.dart',
        'word_collection_preview.dart',
        'sentence_collection_preview.dart',
      };
      final literal = RegExp(r"""['"]guest['"]""");
      final found = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) => file.path != 'lib/data/models/user.dart')
          .where((file) => literal.hasMatch(code(file.path)))
          .map((file) => file.uri.pathSegments.last)
          .toSet();
      expect(found, notYetMoved);
    });

    test('두 저장소가 공용 판단을 쓴다', () {
      for (final path in [
        'lib/core/content/my_sentence_store.dart',
        'lib/core/content/my_word_store.dart',
      ]) {
        expect(code(path), contains('isCloudAccountId(accountId)'),
            reason: path);
      }
    });

    test('판단과 이름을 담은 곳이 하나다', () {
      final source = code('lib/data/models/user.dart');
      expect('bool isCloudAccountId('.allMatches(source).length, 1);
      expect(source, contains("const String guestAccountId = 'guest';"));
      expect(source, contains('accountId != guestAccountId'));
    });
  });
}
