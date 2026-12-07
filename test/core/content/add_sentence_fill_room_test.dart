// 문장 추가 화면: 채우기가 바꿀 칸이 하나라도 남았으면 단추를 열어 둔다(정리 잡 반복 641).
//
// `hasFillRoom`은 원문·뜻·발음 세 칸을 줄마다 `||`로 잇는다. 기존 테스트는
// 발음만 비었거나 셋 다 찬 때만 봐서, 원문과 뜻 사이의 `||`를 `&&`로 바꿔도
// 통과했다. 그러면 뜻·발음을 적어 두고 원문만 받으려 할 때 단추가 닫힌다.
// (`add_sentence_controller_test`는 사용자 작업이 걸려 있어 새 파일에 쓴다.)
//
// 실행: flutter test test/core/content/add_sentence_fill_room_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/add_sentence_controller.dart';
import 'package:parrokit/core/content/sentence_assist.dart';

class _Assist implements SentenceAssist {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  AddSentenceController filled({
    String text = 'Hello',
    String translation = '안녕',
    String pronunciation = '헬로',
  }) {
    final c = AddSentenceController(language: '영어', assist: _Assist());
    addTearDown(c.dispose);
    c.text.text = text;
    c.translation.text = translation;
    c.pronunciation.text = pronunciation;
    return c;
  }

  test('셋 다 손으로 적었으면 바꿀 칸이 없다', () {
    expect(filled().hasFillRoom, isFalse);
  });

  test('한 칸만 비어도 바꿀 칸이 있다', () {
    expect(filled(text: '').hasFillRoom, isTrue, reason: '원문');
    expect(filled(translation: '').hasFillRoom, isTrue, reason: '뜻');
    expect(filled(pronunciation: ' ').hasFillRoom, isTrue, reason: '발음');
  });
}
