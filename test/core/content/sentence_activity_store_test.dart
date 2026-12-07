import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/sentence_activity_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('문장별 말하기, 연습, 루틴 상태를 함께 저장한다', () async {
    const accountId = 'tester';
    const sentenceId = 'basic-en-001';

    await SentenceActivityStore.incrementParrotSpeak(accountId, sentenceId);
    await SentenceActivityStore.incrementParrotSpeak(accountId, sentenceId);
    await SentenceActivityStore.incrementPractice(accountId, sentenceId);
    await SentenceActivityStore.incrementListen(accountId, sentenceId);
    await SentenceActivityStore.incrementListen(accountId, sentenceId);
    await SentenceActivityStore.incrementListen(accountId, sentenceId);
    await SentenceActivityStore.setRoutineEnabled(
      accountId,
      sentenceId,
      false,
    );

    final activity = await SentenceActivityStore.load(accountId, sentenceId);
    expect(activity.parrotSpeakCount, 2);
    expect(activity.practiceCount, 1);
    // 들은 횟수는 그대로 센다. 하루 상한은 친밀도 점수에만 건다(5차 566).
    expect(activity.listenCount, 3);
    expect(activity.listenScore, 2, reason: '친밀도에 더하는 몫은 하루 2점까지');
    expect(activity.lastPracticedAt, isNotNull);
    expect(activity.routineEnabled, isFalse);
  });

  test('좋아요를 저장하고 취소할 수 있다', () async {
    expect((await SentenceActivityStore.load('a', 's1')).liked, isFalse);
    await SentenceActivityStore.setLiked('a', 's1', true);
    expect((await SentenceActivityStore.load('a', 's1')).liked, isTrue);
    await SentenceActivityStore.setLiked('a', 's1', false);
    expect((await SentenceActivityStore.load('a', 's1')).liked, isFalse);
  });

  // 기기에 적힌 글이 깨져 있어도(앱이 쓰다 끊김 등) 문장 창이 터지면 안 된다.
  // 빈 기록으로 읽고, 다음 기록은 새로 쌓인다(정리 잡 반복 552).
  group('깨진 기록', () {
    test('JSON이 아니면 빈 기록으로 읽고 다음 기록은 새로 쌓인다', () async {
      SharedPreferences.setMockInitialValues(
          {'${SentenceActivityStore.keyPrefix}a': '{깨진'});

      expect(await SentenceActivityStore.loadAll('a'), isEmpty);
      expect((await SentenceActivityStore.load('a', 's1')).listenCount, 0);

      await SentenceActivityStore.incrementListen('a', 's1');
      expect((await SentenceActivityStore.load('a', 's1')).listenCount, 1);
    });

    // 한 문장만 깨졌을 때(2026-12-07, 사용자 승인으로 고침). 전에는 맵
    // 전체를 비워서, 다음 기록 한 번에 다른 문장 기록이 모두 덮여 사라졌다.
    test('한 문장 기록만 깨졌으면 그것만 건너뛰고, 다음 기록 뒤에도 나머지는 남는다', () async {
      SharedPreferences.setMockInitialValues({
        '${SentenceActivityStore.keyPrefix}a': jsonEncode({
          's1': {'listenCount': 5},
          's2': {'liked': 'yes'}, // 타입이 틀렸다
        }),
      });

      final all = await SentenceActivityStore.loadAll('a');
      expect(all.keys, ['s1']);
      expect(all['s1']!.listenCount, 5);

      await SentenceActivityStore.incrementListen('a', 's3');
      expect((await SentenceActivityStore.load('a', 's1')).listenCount, 5,
          reason: '다른 문장 기록이 덮여 사라지면 안 된다');
      expect((await SentenceActivityStore.load('a', 's3')).listenCount, 1);
    });

    test('맵이 아닌 JSON도 빈 기록이다', () async {
      SharedPreferences.setMockInitialValues(
          {'${SentenceActivityStore.keyPrefix}a': '[1, 2]'});
      expect(await SentenceActivityStore.loadAll('a'), isEmpty);
    });
  });

  // 메모의 앞뒤 공백을 뗀다(정리 잡 반복 578). 빼도 다 통과했다.
  test('메모는 앞뒤 공백을 떼어 적는다', () async {
    await SentenceActivityStore.setMemo('a', 's1', '  다음엔 천천히  ');
    expect((await SentenceActivityStore.load('a', 's1')).memo, '다음엔 천천히');
  });
}
