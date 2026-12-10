// 몫 사기 실패를 글로 바꾸면 사용자에게 보일 말 그대로다(정리 잡 반복 517).
//
// 화면은 `e.message`를 띄우지만, 로그·`'$e'`·`toString()`으로 옮겨 적는
// 곳에서도 같은 말이어야 한다. 기본 toString이면 `Instance of
// 'ExampleCreditsFailed'`가 되어 무엇이 막혔는지 알 수 없다.
//
// 실행: flutter test test/core/content/example_credits_failed_text_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/example_credits.dart';

void main() {
  test('예외를 글로 바꾸면 그 말 그대로다', () {
    const e = ExampleCreditsFailed(exampleCreditSlowMessage);
    expect(e.toString(), exampleCreditSlowMessage);
    expect('$e', exampleCreditSlowMessage);
  });

  test('모자랄 때의 말도 그대로 옮겨진다', () {
    final e = ExampleCreditsFailed(exampleCreditShortMessage(1, 1));
    expect('$e', '패롯이 2개 모자라요. 지금 1개 있어요.');
  });
}
