// 진도 키를 만드는 곳과 **백업에 담는 목록**이 맞는지(정리 잡 반복 126).
//
// `progress_transfer.dart`는 담을 키 앞머리를 **손으로 적어** 둔다. 그런데 그
// 키를 만드는 곳은 저장소마다 따로 있다. 저장소가 판을 올리면
// (`v1` → `v2`) **그 기록만 백업·이어받기에서 빠진다** — 문장은 돌아오는데
// 익힌 기록만 처음부터가 되고, 아무도 터지지 않으므로 조용하다. 5차 566이
// 바로 그 꼴의 결함이었다.
//
// 실행: flutter test test/core/content/progress_key_parity_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/practice_calendar.dart';
import 'package:parrokit/core/content/parrot_xp_day.dart';
import 'package:parrokit/core/content/practice_log.dart';
import 'package:parrokit/core/content/progress_transfer.dart';
import 'package:parrokit/core/content/sentence_activity_store.dart';
import 'package:parrokit/core/content/speaking_xp.dart';
import 'package:parrokit/core/content/sentence_review_store.dart';
import 'package:parrokit/core/content/word_review_store.dart';

void main() {
  const account = 'uid-1';

  group('키를 만드는 곳이 담는 목록 안이다', () {
    // 공개된 키 만들기를 모두 적는다. 새로 생기면 여기에 더한다.
    final builders = <String, String>{
      'speakingXpKey': speakingXpKey(account),
      'parrotXpKey': parrotXpKey(account),
      'PracticeCalendar.goalKey': PracticeCalendar.goalKey(account),
      'PracticeCalendar.historyKey': PracticeCalendar.historyKey(account),
      'PracticeCalendar.goalsKey': PracticeCalendar.goalsKey(account),
      'PracticeCalendar.totalKey': PracticeCalendar.totalKey(account),
      'PracticeCalendar.wordHistoryKey':
          PracticeCalendar.wordHistoryKey(account),
      // 반복 127에서 앞머리를 열어 묶었다. 저장소가 판을 올리면(v1 → v2)
      // 여기서 잡힌다.
      'WordReviewStore.keyPrefix': '${WordReviewStore.keyPrefix}$account',
      // 문장 복습(2026-12-02). 단어와 같은 권을 쓰고 앞머리만 다르다.
      'SentenceReviewStore.keyPrefix':
          '${SentenceReviewStore.keyPrefix}$account',
      'PracticeLogStore.keyPrefix': '${PracticeLogStore.keyPrefix}$account',
      'SentenceActivityStore.keyPrefix':
          '${SentenceActivityStore.keyPrefix}$account',
      // 이것은 처음부터 공개돼 있었다(반복 128에서 묶었다).
      'ParrotXpDay.key': ParrotXpDay.key(account),
    };

    builders.forEach((name, key) {
      test(name, () {
        expect(isProgressKey(key), isTrue,
            reason: '$key가 백업에 안 담긴다. progress_transfer의 목록을 보라');
      });
    });

    // 단어 쪽 기록은 **단어와 함께만** 담는다. 문장만 고른 백업에 단어 복습
    // 진도가 섞이면 안 된다.
    test('단어 기록은 단어 갈래에만 든다', () {
      final wordHistory = PracticeCalendar.wordHistoryKey(account);
      expect(isProgressKey(wordHistory, sentences: true, words: false), isFalse);
      expect(isProgressKey(wordHistory, sentences: false, words: true), isTrue);
    });

    // 복습 진도는 **단어와 함께만** 담는다. 문장만 고른 백업에 섞이면 안 된다.
    test('복습 진도는 단어 갈래에만 든다', () {
      final key = '${WordReviewStore.keyPrefix}$account';
      expect(isProgressKey(key, sentences: true, words: false), isFalse);
      expect(isProgressKey(key, sentences: false, words: true), isTrue);
    });

    // 문장 복습 진도는 **문장과 함께만** 담는다(2026-12-02).
    test('문장 복습 진도는 문장 갈래에만 든다', () {
      final key = '${SentenceReviewStore.keyPrefix}$account';
      expect(isProgressKey(key, sentences: true, words: false), isTrue);
      expect(isProgressKey(key, sentences: false, words: true), isFalse);
    });

    // 연습 기록과 문장별 친밀도는 문장 쪽이다.
    test('연습 기록과 문장 친밀도는 문장 갈래에만 든다', () {
      for (final key in [
        '${PracticeLogStore.keyPrefix}$account',
        '${SentenceActivityStore.keyPrefix}$account',
      ]) {
        expect(isProgressKey(key, sentences: false, words: true), isFalse,
            reason: key);
        expect(isProgressKey(key, sentences: true, words: false), isTrue,
            reason: key);
      }
    });

    test('문장 기록은 문장 갈래에만 든다', () {
      // 캐릭터 XP와 오늘 준 성취도 문장 쪽이다. 단어 갈래로 옮기면 문장만
      // 고른 백업에서 친밀도가 빠진다.
      for (final key in [
        speakingXpKey(account),
        parrotXpKey(account),
        ParrotXpDay.key(account),
      ]) {
        expect(isProgressKey(key, sentences: false, words: true), isFalse,
            reason: key);
        expect(isProgressKey(key, sentences: true, words: false), isTrue,
            reason: key);
      }
    });
  });

  // 담지 않기로 한 것은 그대로 빠져 있어야 한다. 알림 설정이 따라가면 새
  // 기기에서 끈 알림이 되살아난다(progress_transfer 머리에 적힌 까닭).
  test('기기 설정은 담지 않는다', () {
    for (final key in [
      'parrokit.practice_reminder.enabled.v1',
      'parrokit.practice_reminder.hour.v1',
      'parrokit.home.phrase_settings_seen.v1',
    ]) {
      expect(isProgressKey(key), isFalse, reason: key);
    }
  });

  // 앞머리를 열어 둔 저장소는 **키를 그 앞머리로 만들어야** 한다. 앞머리만
  // 고치고 키는 손으로 적으면 테스트는 통과하면서 저장 자리는 안 바뀐다.
  test('앞머리를 연 셋이 그 앞머리로 키를 만든다', () {
    final files = {
      'lib/core/content/word_review_store.dart': WordReviewStore.keyPrefix,
      'lib/core/content/sentence_review_store.dart':
          SentenceReviewStore.keyPrefix,
      'lib/core/content/practice_log.dart': PracticeLogStore.keyPrefix,
      'lib/core/content/sentence_activity_store.dart':
          SentenceActivityStore.keyPrefix,
    };
    files.forEach((path, prefix) {
      final source = File(path)
          .readAsLinesSync()
          .where((line) => !line.trimLeft().startsWith('//'))
          .join('\n');
      // 복습 기록은 문장 복습과 함께 쓰는 SpacedReviewBook이 키를 만든다
      // (2026-12-02). 그 권에 제 앞머리를 넘기는지 본다.
      final buildsKey = source.contains(r"'$keyPrefix$accountId'") ||
          source.contains('SpacedReviewBook(keyPrefix: keyPrefix');
      expect(buildsKey, isTrue, reason: path);
      // 앞머리를 두 번 적지 않는다(선언 한 줄뿐).
      expect("'$prefix'".allMatches(source).length, 1, reason: path);
    });
    final book = File('lib/core/content/spaced_review_book.dart')
        .readAsStringSync();
    expect(book, contains(r"'$keyPrefix$accountId'"));
  });

  // 담는 목록에 **만드는 곳이 없는 앞머리 둘**이 남아 있다(정리 잡 반복 128).
  //
  // `lib/` 어디에서도 그 키를 만들지 않는다. 크래커 상한 장부와 레벨 보따리는
  // **서버가 센다**(`functions/src/practiceReward.ts`·`levelReward.ts`). 담는
  // 목록의 주석은 아직 '안 담으면 복원한 기기에서 오늘 몫이 비어 상한을 한 번
  // 더 받는다'고 적혀 있는데, 그 장부가 기기에 없으므로 **그 까닭은 더 이상
  // 맞지 않는다.**
  //
  // 지우지 않았다 — 쓰는 곳이 없는 것은 **찾아서 적고 승인받은 뒤에** 지운다
  // (루프 규칙). 대신 지금 사실을 여기 못 박는다. 나중에 기기 쪽 장부가
  // 생기면 이 테스트가 깨지고, 그때 목록이 이미 그 키를 담고 있는지 다시
  // 보게 된다.
  group('만드는 곳이 없는 앞머리', () {
    const orphans = [
      'parrokit.parrot.level_rewards.v1.',
      'parrokit.practice_reward.ledger.v1.',
    ];

    test('목록에는 들어 있다', () {
      for (final prefix in orphans) {
        expect(isProgressKey('${prefix}uid-1'), isTrue, reason: prefix);
      }
    });

    test('lib 어디에서도 그 키를 만들지 않는다', () {
      for (final prefix in orphans) {
        final builders = Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((file) => file.path.endsWith('.dart'))
            .where((file) =>
                file.path != 'lib/core/content/progress_transfer.dart')
            .where((file) => file.readAsStringSync().contains(prefix))
            .map((file) => file.path)
            .toList();
        expect(builders, isEmpty,
            reason: '$prefix를 만드는 곳이 생겼다. 담는 목록을 다시 보라');
      }
    });
  });

  group('손으로 적어 둔 곳이 없다', () {
    String code(String path) => File(path)
        .readAsLinesSync()
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');

    // 키를 만드는 곳은 저장소 하나씩이다. 읽는 쪽이 같은 글을 또 적으면
    // 판을 올릴 때 한쪽만 남는다(반복 126에서 연습 달력이 그랬다).
    test('연습 달력이 옛 XP 키를 손으로 적지 않는다', () {
      final source = code('lib/core/content/practice_calendar.dart');
      expect(source, contains('speakingXpKey(accountId)'));
      expect(source, isNot(contains("'parrokit.speaking.xp")),
          reason: '키를 또 적으면 speaking_xp.dart가 판을 올릴 때 여기만 옛 키를 읽는다');
    });

    // 그 키를 만드는 곳이 둘이 되면 안 된다.
    test('옛 XP 키를 만드는 곳이 lib 전체에 한 곳뿐이다', () {
      final owners = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) =>
              code(file.path).contains("'parrokit.speaking.xp.v1.\$accountId'"))
          .map((file) => file.path)
          .toList();
      expect(owners, ['lib/core/content/speaking_xp.dart']);
    });
  });
}
