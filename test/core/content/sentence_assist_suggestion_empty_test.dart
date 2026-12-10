// AI 제안이 '비었는지'(정리 잡 반복 940).
//
// `WordSuggestion.isEmpty`·`SentenceSuggestion.isEmpty`의 `== null || ….trim().isEmpty`를
// `&&`로 바꿔도 모든 테스트가 통과했다 - 제안은 늘 글이 찬 것만 써 봤다. 바뀌면
// **빈 칸(null)인 제안에서 `!`가 터지고, 빈칸만 온 제안은 '채워진 것'으로 보여 빈 제안
// 안내 대신 빈 칸이 채워진다.**
//
// 실행: flutter test test/core/content/sentence_assist_suggestion_empty_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/sentence_assist.dart';

void main() {
  test('문장 제안: 없거나 빈칸만이면 빈 것, 하나라도 글이 있으면 아니다', () {
    expect(const SentenceSuggestion().isEmpty, isTrue);
    expect(
        const SentenceSuggestion(translation: '  ', pronunciation: '\n')
            .isEmpty,
        isTrue);
    expect(const SentenceSuggestion(translation: '안녕').isEmpty, isFalse);
    expect(const SentenceSuggestion(pronunciation: '하이').isEmpty, isFalse);
  });

  test('낱말 제안: 없거나 빈칸만이고 예문도 없으면 빈 것', () {
    expect(const WordSuggestion().isEmpty, isTrue);
    expect(
        const WordSuggestion(translation: ' ', pronunciation: ' ').isEmpty,
        isTrue);
    expect(const WordSuggestion(translation: '사과').isEmpty, isFalse);
    expect(const WordSuggestion(pronunciation: '애플').isEmpty, isFalse);
    expect(
        const WordSuggestion(examples: [SuggestedExample(text: 'An apple.')])
            .isEmpty,
        isFalse);
  });
}
