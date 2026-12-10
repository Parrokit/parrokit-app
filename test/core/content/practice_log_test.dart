import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/practice_log.dart';
import 'package:shared_preferences/shared_preferences.dart';

PracticeAttempt attempt(
  String id, {
  DateTime? at,
  double? score,
  bool success = false,
  bool manual = false,
  int durationMs = 1000,
}) =>
    PracticeAttempt(
      at: at ?? DateTime.now(),
      sentenceId: id,
      score: score,
      success: success,
      manual: manual,
      durationMs: durationMs,
      heard: 'x',
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('시도를 저장하고 다시 읽는다', () async {
    final before = PracticeLogStore.revision.value;
    await PracticeLogStore.add('u', attempt('a', score: 0.9, success: true));
    final log = await PracticeLogStore.load('u');
    expect(log, hasLength(1));
    expect(log.single.sentenceId, 'a');
    expect(log.single.score, 0.9);
    expect(log.single.success, isTrue);
    expect(log.single.heard, 'x');
    expect(PracticeLogStore.revision.value, before + 1);
  });

  test('오래된 기록은 버리고 최대 개수를 넘으면 앞에서 자른다', () async {
    await PracticeLogStore.add('u',
        attempt('old', at: DateTime.now().subtract(const Duration(days: 200))));
    await PracticeLogStore.add('u', attempt('new'));
    expect(
        (await PracticeLogStore.load('u')).map((a) => a.sentenceId), ['new']);
  });

  // 위 테스트 이름은 '최대 개수'도 말하지만 오래된 것만 봤다. 개수로 자르는
  // 갈래는 아무도 돌리지 않았다(정리 잡 반복 555). 깨지면 기기 저장이 끝없이
  // 커지거나, 거꾸로 방금 한 시도가 잘려 기록에 안 남는다.
  test('최대 개수를 넘으면 가장 오래된 것부터 버리고 방금 한 것은 남긴다', () async {
    final now = DateTime.now();
    final full = [
      for (var i = 0; i < PracticeLogStore.maxEntries; i++)
        attempt('e$i', at: now.subtract(Duration(minutes: 10000 - i))).toJson(),
    ];
    SharedPreferences.setMockInitialValues(
        {'${PracticeLogStore.keyPrefix}u': jsonEncode(full)});

    await PracticeLogStore.add('u', attempt('new'));

    final ids = (await PracticeLogStore.load('u')).map((a) => a.sentenceId);
    expect(ids, hasLength(PracticeLogStore.maxEntries));
    expect(ids.first, 'e1', reason: '가장 오래된 e0 하나만 빠진다');
    expect(ids.last, 'new');
  });

  test('성공률, 최고·최근 점수, 연습 시간을 계산한다', () {
    final t = DateTime(2026, 1, 1);
    final summary = PracticeLogSummary.build([
      attempt('a', at: t, score: 0.5, durationMs: 2000),
      attempt('a',
          at: t.add(const Duration(minutes: 1)),
          score: 0.9,
          success: true,
          durationMs: 3000),
      attempt('a', at: t.add(const Duration(minutes: 2)), score: 0.6),
      attempt('b', at: t, success: true, manual: true, durationMs: 0),
    ]);
    expect(summary.attempts, 3);
    expect(summary.successes, 1);
    expect(summary.manualCount, 1);
    expect(summary.successRate, closeTo(1 / 3, 0.001));
    expect(summary.bestScores['a'], 0.9);
    expect(summary.lastScores['a'], 0.6);
    expect(summary.totalDuration, const Duration(seconds: 6));
  });

  test('문장 id로 걸러서 계산한다', () {
    final summary = PracticeLogSummary.build(
      [
        attempt('a', score: 1, success: true),
        attempt('b', score: 1, success: true)
      ],
      sentenceIds: {'a'},
    );
    expect(summary.attempts, 1);
  });

  test('손상된 기록은 건너뛴다', () {
    expect(PracticeAttempt.fromJson({'at': 'bad'}), isNull);
    expect(PracticeAttempt.fromJson(null), isNull);
  });

  // 읽어 온 점수·걸린 시간의 범위(정리 잡 반복 907). 정상 값만 넣는 테스트뿐이라
  // `fromJson`의 두 `clamp`를 빼도 통과했다 - 그러면 깨진 기록의 1을 넘는 점수나
  // 음수 시간이 그대로 들어와 요약(`PracticeLogSummary.build`)의 최고·최근 점수와 합친
  // 연습 시간이 어긋난다.
  test('읽어 온 점수는 0~1, 걸린 시간은 0 이상으로 묶는다', () {
    final high = PracticeAttempt.fromJson(const <String, dynamic>{
      'at': 0,
      'sentenceId': 's',
      'score': 1.7,
      'durationMs': -500,
    })!;
    expect([high.score, high.durationMs], [1.0, 0]);
    final low = PracticeAttempt.fromJson(
        const <String, dynamic>{'at': 0, 'sentenceId': 's', 'score': -0.2})!;
    expect(low.score, 0.0);
  });
}
