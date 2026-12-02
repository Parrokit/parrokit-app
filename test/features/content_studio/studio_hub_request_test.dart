// 콘텐츠 허브: 만든 소리를 자막 탭으로 보내기(정리 잡 반복 286).
//
// 음성 탭에서 만든 소리를 '자막 만들기'로 보내면 허브가 자막(클립) 탭을 열고 그 파일을 넘긴다.
// `StudioHubProvider`는 이 탭을 숫자 `0`으로 손으로 적어 두었다 — 반복 233에서 허브 탭 자리를
// `ContentStudioHubScreen.clipTab`으로 모았는데 여기만 남아 있었다. 반복 286에서 이름으로 바꿨다(값 같음).
//
// - 보내면 클립 탭을 부탁하고 파일을 맡아 두며 알린다
// - 파일은 한 번만 넘긴다 / 탭 부탁은 비울 수 있다
// - 허브 Provider가 탭을 숫자로 적지 않는다
//
// 실행: flutter test test/features/content_studio/studio_hub_request_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/content-studio/hub/presentation/content_studio_hub_screen.dart';
import 'package:parrokit/features/content-studio/hub/presentation/studio_hub_provider.dart';

void main() {
  test('보내면 클립 탭을 부탁하고 파일을 맡아 두며 알린다', () {
    final hub = StudioHubProvider();
    var notified = 0;
    hub.addListener(() => notified++);
    hub.sendAudioToCaptioning('/tmp/voice.mp3');
    expect(hub.requestedTabIndex, ContentStudioHubScreen.clipTab);
    expect(hub.pendingCaptionFilePath, '/tmp/voice.mp3');
    expect(notified, 1);
  });

  test('파일은 한 번만 넘기고, 탭 부탁은 비울 수 있다', () {
    final hub = StudioHubProvider()..sendAudioToCaptioning('/tmp/a.mp3');
    final got = <String>[];
    hub.consumePendingCaptionFile(got.add);
    hub.consumePendingCaptionFile(got.add);
    expect(got, ['/tmp/a.mp3']);
    expect(hub.pendingCaptionFilePath, isNull);

    hub.clearRequestedTabIndex();
    expect(hub.requestedTabIndex, isNull);
    hub.clearRequestedTabIndex(); // 이미 비었어도 넘어지지 않는다
  });

  test('허브 Provider가 탭을 숫자로 적지 않는다', () {
    final code = File(
            'lib/features/content-studio/hub/presentation/studio_hub_provider.dart')
        .readAsLinesSync()
        .where((l) => !l.trimLeft().startsWith('//'))
        .join('\n');
    expect(RegExp(r'_requestedTabIndex\s*=\s*\d').hasMatch(code), isFalse);
    expect(code, contains('ContentStudioHubScreen.clipTab'));
  });
}
