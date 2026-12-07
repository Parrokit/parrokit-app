// 따라 말하기 화면: 내 차례면 스스로 듣는 쪽의 조건(정리 잡 반복 651).
//
// 스스로 듣기(`autoListen`)를 켜고 끄는 길을 테스트가 안 봐서 둘이 `&&`↔`||`를
// 바꿔도 통과했다.
// - 듣기 예약이 걸린 뒤 내 차례가 끝나면(`autoListen`이 꺼지면) 그 예약은 듣지 않는다
// - 통과하고 다음 문장으로 넘어가기 전에 내 차례가 끝나면 넘기지 않는다
//
// 실행: flutter test test/core/speech/speech_practice_auto_listen_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/speech/phrase_recognizer.dart';
import 'package:parrokit/core/speech/presentation/speech_practice_view.dart';

class _Recognizer implements PhraseRecognizer {
  int starts = 0;
  void Function(String)? onResult;

  @override
  Future<bool> start({
    required String localeId,
    required void Function(String text) onResult,
    required void Function(String? error) onDone,
    void Function(double level)? onLevel,
  }) async {
    starts++;
    this.onResult = onResult;
    return true;
  }

  @override
  Future<void> stop() async {}
}

void main() {
  late _Recognizer recognizer;
  late ValueNotifier<bool> autoListen;
  late List<double?> completes;

  Future<void> show(WidgetTester tester, {bool auto = true}) async {
    recognizer = _Recognizer();
    autoListen = ValueNotifier(auto);
    completes = [];
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: AnimatedBuilder(
          animation: autoListen,
          builder: (_, __) => SpeechPracticeView(
            phrase: 'Hello there!',
            localeId: 'en_US',
            recognizer: recognizer,
            enabled: true,
            reduceMotion: true,
            autoListen: autoListen.value,
            onAttempt: (_) {},
            onBeforeStart: () {},
            onComplete: completes.add,
          ),
        ),
      ),
    ));
  }

  testWidgets('내 차례면 잠깐 뒤 스스로 듣는다', (tester) async {
    await show(tester);
    expect(recognizer.starts, 0);
    await tester.pump(const Duration(milliseconds: 600));
    expect(recognizer.starts, 1);
  });

  // 스스로 듣는 동안에는 마이크 단추가 없어서(다시 하기 단추만 있다) 손으로
  // 멈추기는 내 차례가 아닐 때만 된다. 그 뒤 내 차례가 되면 다시 스스로 듣는다.
  testWidgets('내 차례가 아닐 때 손으로 멈췄어도 내 차례가 되면 스스로 듣는다', (tester) async {
    await show(tester, auto: false);
    await tester.tap(find.byKey(const ValueKey('preview-microphone')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('preview-microphone')));
    await tester.pump();
    expect(recognizer.starts, 1);

    autoListen.value = true;
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(recognizer.starts, 2);
  });

  testWidgets('듣기 예약 뒤 내 차례가 끝나면 그 예약은 듣지 않는다', (tester) async {
    await show(tester);
    await tester.pump(const Duration(milliseconds: 100));
    autoListen.value = false;
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(recognizer.starts, 0);
  });

  testWidgets('통과 뒤 넘어가기 전에 내 차례가 끝나면 넘기지 않는다', (tester) async {
    await show(tester);
    await tester.pump(const Duration(milliseconds: 600));
    recognizer.onResult!('hello there');
    await tester.pump();

    autoListen.value = false;
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(completes, isEmpty);
  });

  testWidgets('통과하면 잠깐 뒤 다음 문장으로 넘긴다', (tester) async {
    await show(tester);
    await tester.pump(const Duration(milliseconds: 600));
    recognizer.onResult!('hello there');
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(completes, [1.0]);
  });
}
