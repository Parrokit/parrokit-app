import 'sentence_mastery.dart';
import 'word_review_store.dart';

/// 단어 등급(사용자 요청 2026-12-03: "단어도 문장처럼 등급 기능 넣어놓자").
///
/// 문장의 친밀도([SentenceAffinity])와 **같은 일곱 단계·같은 이름·같은 뱃지**를
/// 쓴다. 문장은 듣기·따라 말하기 점수로 오르고, 단어는 **복습에서 연달아 맞힌
/// 횟수**([WordReview.step])로 오른다. 따로 저장하지 않는다 - 복습 기록이 곧
/// 등급이다.
///
/// 문장과 다른 점이 하나 있다. 문장 등급은 내려가지 않지만, 단어는 복습에서
/// '다시'를 고르면 연달아 맞힌 횟수가 0이 되어 Lv.1로 돌아간다. 복습 간격이
/// 처음으로 돌아가는 것과 같은 규칙이다(바꿀지는 사용자 몫).
class WordGrade {
  const WordGrade._(this.level, this.name, this.streak);

  /// 1부터 시작하는 단계.
  final int level;
  final String name;

  /// 복습에서 연달아 맞힌 횟수.
  final int streak;

  static int get maxLevel => SentenceAffinity.maxLevel;

  bool get isMax => level >= maxLevel;

  /// 뱃지 그림 번호. 문장과 같은 그림을 쓴다(assets/badges/affinity_1~7).
  int get badgeLevel => level > maxLevel ? maxLevel : level;

  /// 일곱 단계 가운데 어디쯤인지(0~1). 막대에 쓴다.
  double get progress => (level - 1) / (maxLevel - 1);
}

/// 복습 기록으로 등급을 정한다. 기록이 없으면 Lv.1이다.
WordGrade wordGradeOf(WordReview? review) {
  final names = SentenceAffinity.levelNames;
  final streak = (review?.step ?? 0) < 0 ? 0 : (review?.step ?? 0);
  final level = streak + 1 > names.length ? names.length : streak + 1;
  return WordGrade._(level, names[level - 1], streak);
}

/// 등급 막대 아래 안내 한 줄.
String wordGradeHint(WordGrade grade) {
  if (grade.isMax) return '최고 단계예요';
  if (grade.streak <= 0) return '복습에서 맞히면 한 단계씩 올라요';
  return '복습에서 ${grade.streak}번 연달아 맞혔어요 · 한 번 더 맞히면 '
      'Lv.${grade.level + 1}';
}
