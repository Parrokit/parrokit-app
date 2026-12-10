// 문장·단어·연습 쪽의 같음 검사(`==`·`!=`)(정리 잡 반복 684).
//
// `==`와 `!=`를 하나씩 뒤집어 봤더니 아래 둘은 뒤집어도 테스트가 다 통과했다.
// - 언어 이름으로 언어 찾기: 첫 언어(영어)만 물어봐서 `==`를 `!=`로 바꿔도 통과했다.
//   그러면 일본어를 물어도 영어가 나온다
// - 보상이 상한에 걸렸는지(`cap != null`): 아무도 안 봐서 뒤집혀도 몰랐다
//
// 실행: flutter test test/core/content/content_equality_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/learning_languages.dart';
import 'package:parrokit/core/content/practice_reward.dart';

void main() {
  test('언어 이름으로 그 언어를 찾는다(첫 언어가 아니어도)', () {
    for (final language in availableLearningLanguages) {
      expect(learningLanguageFor(language.label).label, language.label);
    }
    expect(learningLanguageFor('없는 말').label,
        availableLearningLanguages.first.label,
        reason: '모르면 첫 언어');
  });

  test('보상은 깎은 상한이 있을 때만 상한에 걸렸다', () {
    expect(const RewardGrant(crackers: 5, rolled: 5).capped, isFalse);
    expect(const RewardGrant(crackers: 0, rolled: 5, cap: RewardCap.day).capped,
        isTrue);
  });
}
