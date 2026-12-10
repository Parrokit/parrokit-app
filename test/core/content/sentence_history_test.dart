import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/default_conversation_sentences.dart';
import 'package:parrokit/core/content/sentence_activity_store.dart';
import 'package:parrokit/core/content/sentence_history.dart';
import 'package:parrokit/core/content/sentence_mastery.dart';

DefaultConversationSentence sentence(String id) => DefaultConversationSentence(
    id: id,
    language: '영어',
    text: id,
    translation: '',
    pronunciation: '',
    topic: '');

void main() {
  final sentences = [
    for (final id in ['a', 'b', 'c', 'd']) sentence(id)
  ];

  test('기록이 없으면 빈 상태이고 모두 새 문장이다', () {
    final summary = SentenceHistorySummary.build(sentences, const {});
    expect(summary.isEmpty, isTrue);
    expect(summary.masteryCounts[SentenceMastery.fresh], 4);
    expect(summary.recent, isEmpty);
  });

  test('합계, 숙련도 분포, 최근 순서를 계산한다', () {
    final summary = SentenceHistorySummary.build(sentences, {
      'a': SentenceActivity(
          practiceCount: 5, lastPracticedAt: DateTime(2026, 1, 1)),
      'b': SentenceActivity(
          practiceCount: 1,
          listenCount: 2,
          lastPracticedAt: DateTime(2026, 1, 3)),
    });
    expect(summary.practicedCount, 2);
    expect(summary.totalPractice, 6);
    expect(summary.totalListen, 2);
    expect(summary.masteryCounts[SentenceMastery.familiar], 1);
    expect(summary.masteryCounts[SentenceMastery.learning], 1);
    expect(summary.masteryCounts[SentenceMastery.fresh], 2);
    expect(summary.recent.map((i) => i.sentence.id), ['b', 'a']);
  });

  test('많이 듣고 따라 말하기가 적은 문장을 추천한다', () {
    final summary = SentenceHistorySummary.build(sentences, {
      'a': const SentenceActivity(listenCount: 9, practiceCount: 1),
      'b': const SentenceActivity(listenCount: 9, practiceCount: 5),
      'c': const SentenceActivity(listenCount: 2),
    });
    expect(summary.needsWork.map((i) => i.sentence.id), ['a']);
  });

  // 후보가 하나뿐이면 정렬이 돌지 않는다(정리 잡 반복 558, 78줄이 한 번도
  // 안 돌았다). 홈 대시보드 '더 연습할 문장'은 많이 들은 것부터 세 개다.
  test('추천은 많이 들은 것부터, 기본 세 개까지', () {
    final five = [
      for (final id in ['e1', 'e2', 'e3', 'e4', 'e5']) sentence(id)
    ];
    final activities = {
      'e1': const SentenceActivity(listenCount: 3), // 딱 문턱
      'e2': const SentenceActivity(listenCount: 12),
      'e3': const SentenceActivity(listenCount: 6),
      'e4': const SentenceActivity(listenCount: 9),
      'e5': const SentenceActivity(listenCount: 15),
    };

    expect(
        SentenceHistorySummary.build(five, activities)
            .needsWork
            .map((i) => i.sentence.id),
        ['e5', 'e2', 'e4']);
    expect(
        SentenceHistorySummary.build(five, activities, needsWorkLimit: 10)
            .needsWork
            .map((i) => i.sentence.id),
        ['e5', 'e2', 'e4', 'e3', 'e1'],
        reason: '세 번 들은 문장도 후보다');
  });

  // 홈 대시보드 '최근 연습'은 다섯 개까지다. 그 자르기를 없애도 다 통과했다
  // (정리 잡 반복 569) - 기존 테스트는 연습한 문장이 둘뿐이었다.
  test('최근 연습은 최신 것부터 기본 다섯 개, 연습 안 한 문장은 빼고', () {
    final seven = [for (var i = 1; i <= 7; i++) sentence('r$i')];
    final activities = {
      for (var i = 1; i <= 6; i++)
        'r$i': SentenceActivity(
            practiceCount: 1, lastPracticedAt: DateTime(2026, 1, i)),
      'r7': const SentenceActivity(listenCount: 4), // 듣기만 했다
    };

    expect(
        SentenceHistorySummary.build(seven, activities)
            .recent
            .map((i) => i.sentence.id),
        ['r6', 'r5', 'r4', 'r3', 'r2']);
    expect(
        SentenceHistorySummary.build(seven, activities, recentLimit: 2)
            .recent
            .map((i) => i.sentence.id),
        ['r6', 'r5']);
  });
}
