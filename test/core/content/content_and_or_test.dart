// 문장·단어·연습 쪽 조건문의 `&&`/`||`(정리 잡 반복 629).
//
// `&&`와 `||`를 하나씩 뒤집어 봤더니 아래 여덟 곳은 뒤집어도 이 파일들을
// 부르는 테스트가 다 통과했다. 테스트가 조건 한쪽만 걸리는 값을 주지 않았다.
// - 내 문장 고치기: 다른 문장이 있어도 같은 글이 아니면 고친다
// - 내 단어·연습 기록 읽기: 칸 하나만 이상해도 버린다(던지지 않는다)
// - 연습 기록 요약: 음성 시도나 직접 센 횟수 중 하나만 있어도 비지 않았다
// - 덜 익숙한 순: 시각 없는 문장이 앞일 때만 -1
// - 받은 파일: 첫 글자만 `P`이거나 둘째만 `K`인 CSV는 xlsx가 아니다
// - 차단 목록: 글이 아닌 값이 섞여 있어도 나머지 차단은 듣는다
//
// 실행: flutter test test/core/content/content_and_or_test.dart
import 'dart:convert';
import 'dart:typed_data';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/my_sentence_store.dart';
import 'package:parrokit/core/content/my_word_store.dart';
import 'package:parrokit/core/content/practice_log.dart';
import 'package:parrokit/core/content/practice_reminder.dart';
import 'package:parrokit/core/content/sentence_transfer.dart';
import 'package:parrokit/core/content/shared_sentence_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/sentence_seed.dart';

void main() {
  group('내 문장 고치기', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('다른 문장이 있어도 글이 겹치지 않으면 고친다', () async {
      await MySentenceStore.add('guest', language: '영어', text: 'Hello');
      await MySentenceStore.add('guest', language: '영어', text: 'Bye');
      final hello = (await MySentenceStore.load('guest'))
          .firstWhere((s) => s.text == 'Hello');

      expect(
          await MySentenceStore.update('guest', hello.id,
              text: 'Hello', language: '영어', translation: '안녕'),
          isTrue);
      final saved = (await MySentenceStore.load('guest'))
          .firstWhere((s) => s.id == hello.id);
      expect(saved.translation, '안녕');
    });
  });

  group('내 단어 읽기', () {
    Map<String, Object?> word(
            {Object? id = 'w1',
            Object? language = '영어',
            Object? text = 'cat'}) =>
        {'id': id, 'language': language, 'word': text};

    test('id·언어·단어 중 하나만 글이 아니어도 버린다', () {
      expect(MyWord.fromJson(word(id: 1)), isNull);
      expect(MyWord.fromJson(word(language: 1)), isNull);
      expect(MyWord.fromJson(word(text: 1)), isNull);
      expect(MyWord.fromJson(word())?.word, 'cat');
    });
  });

  group('연습 기록', () {
    test('시각이나 문장 id 중 하나만 이상해도 버린다', () {
      expect(PracticeAttempt.fromJson({'at': 1, 'sentenceId': 5}), isNull);
      expect(PracticeAttempt.fromJson({'at': 'x', 'sentenceId': 's'}), isNull);
      expect(PracticeAttempt.fromJson({'at': 1, 'sentenceId': 's'})?.sentenceId,
          's');
    });

    PracticeLogSummary summary({int attempts = 0, int manual = 0}) =>
        PracticeLogSummary(
          attempts: attempts,
          successes: 0,
          manualCount: manual,
          totalDuration: Duration.zero,
          bestScores: const {},
          lastScores: const {},
        );

    test('음성 시도나 직접 센 횟수 중 하나만 있어도 비지 않았다', () {
      expect(summary().isEmpty, isTrue);
      expect(summary(attempts: 1).isEmpty, isFalse);
      expect(summary(manual: 1).isEmpty, isFalse);
    });
  });

  group('덜 익숙한 순', () {
    test('횟수가 같으면 먼저 한 문장이 앞, 뒤에 적혀 있어도', () {
      final day = DateTime(2026, 12, 1);
      final ordered = orderReminderLines([
        ReminderCandidate(text: 'late', practiceCount: 1, lastPracticedAt: day),
        ReminderCandidate(
            text: 'early',
            practiceCount: 1,
            lastPracticedAt: day.subtract(const Duration(days: 3))),
      ], ReminderPick.leastPracticed);
      expect(ordered, ['early', 'late']);
    });
  });

  group('주소에서 받은 파일', () {
    test('첫 두 글자 중 하나만 PK와 같은 CSV는 CSV로 읽는다', () {
      for (final csv in ['OK,뜻\nHello,안녕\n', 'PA,뜻\nHello,안녕\n']) {
        final rows = SentenceTransfer.parseDownloaded(
            Uint8List.fromList(utf8.encode(csv)));
        expect(rows.map((r) => r.text), contains('Hello'), reason: csv);
      }
    });
  });

  group('차단 목록', () {
    test('글이 아닌 값이 섞여 있어도 나머지 차단은 듣는다', () async {
      final firestore = FakeFirebaseFirestore();
      final repo = FirestoreSharedSentenceRepository(firestore: firestore);
      await seedSentence(firestore, 'mine',
          ownerId: 'u1', visibility: 'public');
      await seedSentence(firestore, 'theirs',
          ownerId: 'bad', text: 'Blocked one', visibility: 'public');
      await firestore.collection('users').doc('v').set({
        'blockedUserIds': ['bad', 7, ''],
      });

      final list = await repo.list(language: '영어', viewerId: 'v');

      expect(list.map((s) => s.id), ['mine']);
    });
  });

  // 간격 알림의 칸 넣기는 '지금+여유 뒤인가'와 '앞 칸보다 뒤인가'를 줄 끝
  // `&&`로 잇는다. 그 `&&`를 `||`로 바꿔도 통과했다(정리 잡 반복 642) — 그러면
  // 시작 시각이 코앞이면 이미 지났을 시각에 첫 알림을 건다.
  group('간격 알림의 첫 칸', () {
    test('시작 시각이 여유(10초)보다 가까우면 그 칸은 건너뛴다', () {
      final now = DateTime(2026, 12, 8, 8, 59, 55);
      final times = reminderTimes(now, 9, 0,
          days: 1, intervalMinutes: 60, endHour: 11, jitterMinutes: 0);
      expect(times, [DateTime(2026, 12, 8, 10), DateTime(2026, 12, 8, 11)]);
    });
  });
}
