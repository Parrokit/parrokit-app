// 문장 추가 화면: 늦게 온 '실패' 답은 버린다(정리 잡 반복 628).
//
// 채우기는 요청마다 번호(token)를 매기고, 언어를 바꾸면 번호를 올려 앞 요청의
// 답을 버린다. 성공 답을 버리는 길은 기존 테스트가 보지만, **실패로 끝나는
// 세 갈래**(횟수 다 씀·쓸 수 없음·그 밖의 실패)는 아무도 보지 않아서
// `_disposed || token != _fillToken`을 `&&`로 바꿔도 다 통과했다. 그러면 언어를
// 바꾼 뒤 늦게 온 옛 실패가 새 화면의 상태를 '횟수 다 씀' 등으로 덮어쓴다.
// (`add_sentence_controller_test`는 사용자 작업이 걸려 있어 새 파일에 쓴다.)
//
// 실행: flutter test test/core/content/add_sentence_stale_failure_test.dart
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/add_sentence_controller.dart';
import 'package:parrokit/core/content/sentence_assist.dart';

/// 채우기 답을 테스트가 정한 때에 돌려준다.
class _Assist implements SentenceAssist {
  final pending = Completer<SentenceComplete>();

  @override
  Future<SentenceComplete> complete({
    required String language,
    String text = '',
    String translation = '',
    String pronunciation = '',
    bool word = false,
  }) =>
      pending.future;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  for (final (name, error) in <(String, Object)>[
    ('횟수 다 씀', const SentenceAssistQuotaExceeded()),
    ('쓸 수 없음', const SentenceAssistUnavailable()),
    ('그 밖의 실패', StateError('boom')),
  ]) {
    test('언어를 바꾼 뒤 늦게 온 옛 실패($name)는 상태를 건드리지 않는다', () async {
      final assist = _Assist();
      final c = AddSentenceController(language: '영어', assist: assist);
      addTearDown(c.dispose);
      c.text.text = 'Hello';

      final filling = c.fill();
      expect(c.fillStatus, AssistStatus.loading);

      c.setLanguage('일본어');
      expect(c.fillStatus, AssistStatus.idle);

      assist.pending.completeError(error);
      await filling;
      expect(c.fillStatus, AssistStatus.idle);
    });
  }
}
