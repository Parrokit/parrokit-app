import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/speech/speech_match.dart';

void main() {
  test('대소문자와 문장부호는 무시한다', () {
    expect(speechMatchScore('Hello there!', 'hello there'), 1);
  });

  test('일부만 말하면 비율만큼 점수를 준다', () {
    expect(speechMatchScore('abcd', 'ab'), 0.5);
  });

  test('다른 문장은 낮고 빈 입력은 0이다', () {
    expect(speechMatchScore('Hello there', 'xyz'), lessThan(0.3));
    expect(speechMatchScore('Hello', ''), 0);
  });

  test('공백 없는 일본어, 중국어도 글자 단위로 비교한다', () {
    expect(speechMatchScore('こんにちは', 'こんにちは'), 1);
    expect(speechMatchScore('你好吗', '你好'), closeTo(2 / 3, 0.001));
  });

  test('상관없는 긴 말은 목표 글자가 흩어져 있어도 통과하지 않는다', () {
    expect(
        speechMatchScore(
            'Thank you', 'I think the food was okay and you know it'),
        lessThan(speechPassScore));
    expect(
        speechMatchScore(
            'Hello there!', 'well hello everyone out there in the theater'),
        lessThan(speechPassScore));
  });

  test('조금 덧붙여 말한 것은 그대로 통과한다', () {
    expect(speechMatchScore('Nice to meet you.', 'nice to meet you too'), 1);
    expect(speechMatchScore('Can I get a coffee?', 'can I get a coffee please'),
        1);
  });

  // 목표가 비거나 문장부호뿐이면(지운 문장·부호만 남은 문장) 0이다. 위 테스트는
  // 들은 말이 빈 쪽만 봐서 `a.isEmpty || b.isEmpty`를 `&&`로 바꿔도 통과했다
  // (정리 잡 반복 644) - 그러면 0을 0으로 나눠 NaN이 나온다.
  test('목표가 비거나 문장부호뿐이면 들은 말이 있어도 0이다', () {
    expect(speechMatchScore('', 'hello'), 0);
    expect(speechMatchScore('?!', 'hello'), 0);
  });
}
