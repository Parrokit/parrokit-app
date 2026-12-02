// 콘텐츠 제작 허브의 탭 자리를 이름으로 부른다(정리 잡 반복 233).
//
// 보관함은 탭 순서를 바꾼 뒤 숫자로 적어 둔 자리가 엉뚱한 탭을 열었다(단어 추가 →
// 클립 탭, 사용자 제보 2026-12-02). 허브 탭 번호도 라우터·첫 화면(bridge)·챗봇·제목에
// 숫자로 흩어져 있었다. 지금 값은 맞았지만 순서를 바꾸면 같은 일이 난다. 이름
// (`ContentStudioHubScreen.clipTab` 등)으로 모으고 숫자가 다시 들어오지 않는지 본다.
//
// 보관함 + 시트의 `?tab=1`·`?tab=2`(collection_shell_screen.dart)는 그 파일에 커밋 안 한
// 탭 고침이 있어 이번에 함께 바꾸지 않았다(refactor-notes 반복 233).
//
// 실행: flutter test test/features/content_studio/studio_tab_order_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/content-studio/hub/presentation/content_studio_hub_screen.dart';

String _code(String path) => File(path)
    .readAsLinesSync()
    .where((line) => !line.trimLeft().startsWith('//'))
    .join('\n');

const _hub =
    'lib/features/content-studio/hub/presentation/content_studio_hub_screen.dart';
const _bridge =
    'lib/features/content-studio/hub/presentation/content_studio_bridge_screen.dart';
const _router = 'lib/core/app/router/app_router.dart';

void main() {
  test('탭 자리는 클립 - 음성 - 영상', () {
    expect(ContentStudioHubScreen.clipTab, 0);
    expect(ContentStudioHubScreen.voiceTab, 1);
    expect(ContentStudioHubScreen.videoTab, 2);
  });

  test('화면 차례가 탭 자리와 같다', () {
    final code = _code(_hub);
    final pages = [
      code.indexOf('CaptioningScreen('),
      code.indexOf('TtsScreen('),
      code.indexOf('VideoScreen('),
    ];
    for (final at in pages) {
      expect(at, greaterThan(-1));
    }
    expect(pages, orderedEquals(List.of(pages)..sort()),
        reason: '화면 차례가 바뀌면 이름이 가리키는 탭도 바뀐다');
  });

  test('라우터는 허브 탭을 숫자로 적지 않는다', () {
    final code = _code(_router);
    expect(
        RegExp(r'ContentStudioHubScreen\(\s*initialIndex:\s*\d').hasMatch(code),
        isFalse);
    expect(RegExp(r'\.clamp\(\s*0\s*,\s*2\s*\)').hasMatch(code), isFalse);
    for (final name in ['clipTab', 'voiceTab', 'videoTab']) {
      expect(code, contains('ContentStudioHubScreen.$name'));
    }
  });

  test('첫 화면(bridge)은 탭을 이름으로 연다', () {
    final code = _code(_bridge);
    expect(RegExp(r'openTab\(\s*\d').hasMatch(code), isFalse);
    String tabAfter(String key) {
      final at = code.indexOf("ValueKey('$key')");
      expect(at, greaterThan(-1));
      return RegExp(r'openTab\(\s*ContentStudioHubScreen\.(\w+)\)')
          .firstMatch(code.substring(at))!
          .group(1)!;
    }

    expect(tabAfter('studio-open-captioning'), 'clipTab');
    expect(tabAfter('studio-open-tts'), 'voiceTab');
    expect(tabAfter('studio-open-video'), 'videoTab');
  });

  test('챗봇도 탭을 이름으로 보낸다', () {
    final bubble = _code(
        'lib/features/content-studio/chat-bot/presentation/widgets/chat_bubble.dart');
    expect(bubble, contains('isVideo'));
    expect(RegExp(r'isVideo\s*\?\s*\d').hasMatch(bubble), isFalse);
    expect(bubble, contains('ContentStudioHubScreen.videoTab'));
    expect(bubble, contains('ContentStudioHubScreen.voiceTab'));

    final sheet = _code(
        'lib/features/content-studio/chat-bot/presentation/widgets/video_prompt_recommendation_sheet.dart');
    expect(RegExp(r'onTriggerAction\(\s*\d').hasMatch(sheet), isFalse);
    expect(
        RegExp(r'onTriggerAction\(\s*ContentStudioHubScreen\.videoTab')
            .hasMatch(sheet),
        isTrue);
  });

  test('허브 안(제목·챗봇·마지막 탭)도 숫자로 비교하지 않는다', () {
    final code = _code(_hub);
    expect(RegExp(r'tabIndex\s*==\s*\d').hasMatch(code), isFalse);
    expect(RegExp(r'^\s*\d\s*=>', multiLine: true).hasMatch(code), isFalse);
    expect(RegExp(r'\?\s*2\s*:\s*1').hasMatch(code), isFalse);
  });
}
