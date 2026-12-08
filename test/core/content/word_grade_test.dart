// 단어 등급(사용자 요청 2026-12-03: "단어도 문장처럼 등급 기능 넣어놓자").
//
// 문장의 친밀도와 같은 일곱 단계·같은 이름을 쓰고, 복습에서 연달아 맞힌
// 횟수로 정한다. 따로 저장하지 않는다.
//
// 실행: flutter test test/core/content/word_grade_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/sentence_activity_store.dart';
import 'package:parrokit/core/content/sentence_mastery.dart';
import 'package:parrokit/core/content/word_grade.dart';
import 'package:parrokit/core/content/word_review_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('기록이 없거나 복습 전이면 Lv.1 낯선', () {
    for (final review in [null, const WordReview()]) {
      final grade = wordGradeOf(review);
      expect([grade.level, grade.name, grade.streak], [1, '낯선', 0]);
      expect(grade.progress, 0);
      expect(grade.isMax, isFalse);
    }
  });

  test('연달아 맞힌 횟수만큼 오르고 일곱 단계에서 멈춘다', () {
    final names = [
      for (var step = 0; step <= 8; step++)
        'Lv.${wordGradeOf(WordReview(step: step)).level} '
            '${wordGradeOf(WordReview(step: step)).name}'
    ];
    expect(names, [
      'Lv.1 낯선',
      'Lv.2 익숙한',
      'Lv.3 편안한',
      'Lv.4 자연스러운',
      'Lv.5 능숙한',
      'Lv.6 몸에 붙은',
      'Lv.7 내 말 같은',
      'Lv.7 내 말 같은',
      'Lv.7 내 말 같은',
    ]);
    final top = wordGradeOf(const WordReview(step: 6));
    expect(top.isMax, isTrue);
    expect(top.progress, 1);
    expect(top.badgeLevel, 7);
  });

  test('단계 이름과 수는 문장의 친밀도와 같다', () {
    expect(WordGrade.maxLevel, SentenceAffinity.maxLevel);
    expect(SentenceAffinity.levelNames, hasLength(SentenceAffinity.maxLevel));
    // 문장이 Lv.1일 때의 이름과 단어가 Lv.1일 때의 이름이 같다.
    expect(affinityOf(const SentenceActivity()).name,
        wordGradeOf(null).name);
    expect(SentenceAffinity.levelNames.first, '낯선');
    expect(SentenceAffinity.levelNames.last, '내 말 같은');
  });

  test('안내 한 줄', () {
    expect(wordGradeHint(wordGradeOf(null)), '복습에서 맞히면 한 단계씩 올라요');
    expect(wordGradeHint(wordGradeOf(const WordReview(step: 2))),
        '복습에서 2번 연달아 맞혔어요 · 한 번 더 맞히면 Lv.4');
    expect(wordGradeHint(wordGradeOf(const WordReview(step: 9))), '최고 단계예요');
  });

  test('복습에서 맞히면 오르고, 다시를 고르면 Lv.1로 돌아간다', () async {
    SharedPreferences.setMockInitialValues({});
    var review = await WordReviewStore.record('guest', 'w1',
        rating: ReviewRating.known);
    expect(wordGradeOf(review).level, 2);
    review = await WordReviewStore.record('guest', 'w1',
        rating: ReviewRating.easy);
    expect(wordGradeOf(review).level, 3);
    review = await WordReviewStore.record('guest', 'w1',
        rating: ReviewRating.again);
    expect(wordGradeOf(review).level, 1, reason: '지금 규칙: 다시면 처음으로');
  });

  // 뱃지 그림은 단계마다 하나씩 있어야 한다(사용자 요청 2026-12-03: "affinity_6,
  // 7도 만들어"). 전에는 그림이 다섯 개뿐이라, 문장 상세의 작은 뱃지가 Lv.6·7
  // 에서 없는 파일을 찾았다.
  test('단계마다 뱃지 그림이 있고, 문장·단어가 제 단계 그림을 쓴다', () {
    for (var level = 1; level <= SentenceAffinity.maxLevel; level++) {
      expect(File('assets/badges/affinity_$level.svg').existsSync(), isTrue,
          reason: 'Lv.$level 뱃지 그림이 없다');
    }
    expect(File('assets/badges/affinity_${SentenceAffinity.maxLevel + 1}.svg')
        .existsSync(), isFalse);
    // 문장: 150점이면 Lv.7.
    final top = affinityOf(const SentenceActivity(
        listenCount: 150, listenPoints: 150));
    expect(top.level, 7);
    expect(top.badgeLevel, 7);
    expect(wordGradeOf(const WordReview(step: 5)).badgeLevel, 6);
  });
}
