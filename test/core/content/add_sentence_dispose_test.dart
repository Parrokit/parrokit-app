// 문장 추가 화면을 닫은 뒤 늦게 온 응답(정리 잡 반복 787, 참·거짓 뒤집기).
// 닫으면(`dispose`) 표시를 세워, 그 뒤에 온 채우기 답·횟수 답은 버린다. 표시가
// 안 서면 닫힌 입력칸에 글을 쓰고 닫힌 컨트롤러가 알리려다 넘어진다.
// 서버가 쉬다 깨면 답이 15초쯤 걸려, 그 사이 화면을 닫는 일이 흔하다.
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/add_sentence_controller.dart';
import 'package:parrokit/core/content/sentence_assist.dart';

class _SlowAssist implements SentenceAssist {
  final completeGate = Completer<SentenceComplete>();
  final usageGate = Completer<void>();

  @override
  int? remainingToday;
  @override
  int? dailyLimit;

  @override
  Future<void> refreshUsage() => usageGate.future;

  @override
  Future<SentenceComplete> complete({
    required String language,
    String text = '',
    String translation = '',
    String pronunciation = '',
    bool word = false,
  }) =>
      completeGate.future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('닫은 뒤에 온 채우기 답은 버린다', () async {
    final assist = _SlowAssist();
    final controller = AddSentenceController(language: '영어', assist: assist);
    controller.text.text = 'Hello';
    final filling = controller.fill();

    controller.dispose();
    assist.completeGate.complete(
        const SentenceComplete(translation: '안녕', pronunciation: '헬로'));
    await expectLater(filling, completes);
  });

  test('닫은 뒤에 온 횟수 답도 버린다', () async {
    final assist = _SlowAssist();
    final controller = AddSentenceController(language: '영어', assist: assist);
    final loading = controller.loadUsage();

    controller.dispose();
    assist.usageGate.complete();
    await expectLater(loading, completes);
  });
}
