// 음성 인식이 끝났다는 알림(정리 잡 반복 801, `&&`·`||` 바꾸기).
//
// `SpeechToTextRecognizer`는 플러그인 상태가 'done'이나 'notListening'이면
// 듣기가 끝났다고 알린다(`onDone(null)`). 그 상태를 보내 보는 테스트가 없어서
// `status == 'done' || status == 'notListening'`을 `&&`로 바꿔도 다 통과했다 -
// 그러면 끝 알림이 영영 안 와서 따라 말하기 화면이 '듣는 중'에 머문다.
// 플러그인 채널을 흉내 내서 상태를 보낸다.
//
// 실행: flutter test test/core/speech/phrase_recognizer_status_test.dart
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/utils/app_audio_session.dart';
import 'package:parrokit/core/speech/phrase_recognizer.dart';

const _channel = 'plugin.csdcorp.com/speech_to_text';

Future<void> _status(String status) =>
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
      _channel,
      const StandardMethodCodec()
          .encodeMethodCall(MethodCall('notifyStatus', status)),
      (_) {},
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final realApply = AppAudioSession.apply;
  final done = <String?>[];
  final recognizer = SpeechToTextRecognizer();

  setUpAll(() {
    AppAudioSession.apply = (_) async {};
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel(_channel), (call) async {
      switch (call.method) {
        case 'initialize':
        case 'listen':
          return true;
      }
      return null;
    });
  });

  tearDownAll(() {
    AppAudioSession.apply = realApply;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel(_channel), null);
  });

  setUp(() async {
    done.clear();
    final started = await recognizer.start(
      localeId: 'en_US',
      onResult: (_) {},
      onDone: done.add,
    );
    expect(started, isTrue);
  });

  test("'notListening'이 오면 끝났다고 알린다", () async {
    await _status('listening');
    expect(done, isEmpty, reason: '듣는 중은 끝이 아니다');
    await _status('notListening');
    expect(done, [null]);
  });

  // 플러그인은 들은 말 없이 끝나면 'doneNoResult'를 보내고, 감싼 층이 그것을
  // 'done'으로 바꿔 넘긴다(들은 말이 있으면 마지막 결과 뒤에 'done'이 온다).
  test("아무 말도 못 듣고 끝나도('done') 끝났다고 알린다", () async {
    await _status('listening');
    await _status('doneNoResult');
    expect(done, [null]);
  });
}
