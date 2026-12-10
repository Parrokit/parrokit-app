// 요청 id를 싣는 칸 이름을 서버와 맞춘다(정리 잡 반복 177).
//
// 서버는 `requestIdOf(request.data?.requestId)`로 장부 키를 만든다. 칸 이름이
// 틀리면 서버는 **칸이 없다고 보고 새 id를 만든다** - 같은 일을 다시 청해도
// 알아보지 못해 두 번 깎이거나 두 번 받는다. id의 꼴은 `request_id_test`가
// 이미 묶었는데 **칸 이름은 묶이지 않았다.** 다섯 파일 여섯 자리가 손으로 적었다
// (반복 177·178에서 모두 옮겼다).
//
// 실행: flutter test test/core/shared/utils/request_id_field_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/utils/request_id.dart';

const _declarationFile = 'lib/core/shared/utils/request_id.dart';

/// 앱이 부르는 서버 함수 → (그 함수가 있는 서버 파일, 부르는 앱 파일).
const _calls = {
  'grantPracticeReward': (
    'functions/src/practiceReward.ts',
    'lib/core/content/reward_service.dart'
  ),
  'buyExampleCredits': (
    'functions/src/exampleCredits.ts',
    'lib/core/content/example_credits.dart'
  ),
  'buyAssistCredits': (
    'functions/src/exampleCredits.ts',
    'lib/core/content/example_credits.dart'
  ),
  'exchangeCurrency': (
    'functions/src/wallet.ts',
    'lib/core/infrastructure/services/firebase/firebase_user_service.dart'
  ),
  // 반복 178에서 옮겼다.
  'generateTts': (
    'functions/src/contentStudioAi.ts',
    'lib/features/content-studio/tts/data/data_sources/tts_remote_data_source.dart'
  ),
  'generateCaptions': (
    'functions/src/captioningAi.ts',
    'lib/features/content-studio/captioning/data/services/remote_caption_draft_service.dart'
  ),
};

/// 그 자리에 올 수 있는 칸 이름 글자(틀린 이름까지).
final _fieldLiteral = RegExp(r"'requestI[dD][A-Za-z]*'");

String _code(String path) => File(path)
    .readAsLinesSync()
    .where((line) => !line.trimLeft().startsWith('//'))
    .join('\n');

/// 서버 파일에서 [function] 본문(다음 `export` 앞까지).
String _serverFunction(String path, String function) {
  final source = File(path).readAsStringSync();
  final at = source.indexOf('export const $function ');
  if (at < 0) throw StateError('$path에서 $function을 못 찾았다');
  final next = source.indexOf('\nexport ', at + 1);
  return source.substring(at, next < 0 ? source.length : next);
}

/// 서버 함수가 그 칸을 읽는가. 두 꼴: `request.data?.requestId`,
/// `const {…, requestId} = request.data`.
bool _serverReads(String body, String field) =>
    RegExp('request\\.data\\?\\.$field\\b').hasMatch(body) ||
    RegExp('const \\{[^}]*\\b$field\\b[^}]*\\} = request\\.data')
        .hasMatch(body);

void main() {
  test('부르는 서버 함수가 모두 같은 이름으로 요청 id를 읽는다', () {
    _calls.forEach((function, files) {
      final (serverFile, appFile) = files;
      expect(
          _serverReads(_serverFunction(serverFile, function), requestIdField),
          isTrue,
          reason: '$function이 $requestIdField를 안 읽는다');
      expect(_code(appFile), contains('requestIdField:'), reason: appFile);
    });
  });

  // 레벨 보따리는 서버가 **구간으로** 장부 키를 만든다(`levelRewardKey`, 5차).
  // 앱이 요청 id를 실었지만 서버가 안 읽어서, 사용자 승인으로 뺐다
  // (2026-12-02). 서버가 다시 읽기 시작하면 위 목록으로 옮기고 다시 싣는다.
  test('레벨 보따리는 요청 id를 싣지 않고, 서버도 읽지 않는다', () {
    final body =
        _serverFunction('functions/src/levelReward.ts', 'claimLevelReward');
    expect(_serverReads(body, requestIdField), isFalse);
    expect(body, contains('levelRewardKey('));
    final app = _code('lib/core/content/reward_service.dart');
    final at = app.indexOf("httpsCallable('claimLevelReward')");
    expect(at, greaterThan(-1));
    final request = app.substring(at, app.indexOf('.timeout(', at));
    expect(request, contains("'level': level"));
    expect(request, isNot(contains(requestIdField)));
  });

  // 반복 177에서 넷, 178에서 자막·음성 둘을 옮겼다. 여섯 → 0.
  test('앱은 칸 이름을 손으로 적지 않는다', () {
    final offenders = <String>[
      for (final entity in Directory('lib').listSync(recursive: true))
        if (entity is File &&
            entity.path.endsWith('.dart') &&
            entity.path != _declarationFile)
          for (final m in _fieldLiteral.allMatches(_code(entity.path)))
            '${entity.path}: ${m.group(0)}',
    ];
    expect(offenders, isEmpty);
  });

  // 이 검사의 꼴이 살아 있는지(반복 154·155의 교훈).
  test('위 검사가 서버의 두 꼴을 모두 알아본다', () {
    expect(_serverReads('x(request.data?.requestId)', 'requestId'), isTrue);
    expect(
        _serverReads(
            'const {direction, amount, requestId} = request.data ?? {};',
            'requestId'),
        isTrue);
    // 앞부분만 같은 다른 이름은 읽는 것으로 치지 않는다.
    expect(_serverReads('x(request.data?.requestIds)', 'requestId'), isFalse);
    expect(_serverReads('const {requestIds} = request.data', 'requestId'),
        isFalse);
    expect(_fieldLiteral.hasMatch("'requestId': id"), isTrue);
    expect(_fieldLiteral.hasMatch("'requestID': id"), isTrue);
    expect(_fieldLiteral.hasMatch('requestIdField: id'), isFalse);
    expect(_fieldLiteral.hasMatch(_code(_declarationFile)), isTrue);
    // 함수 본문을 다음 export 앞에서 끊는다.
    final buy =
        _serverFunction('functions/src/exampleCredits.ts', 'buyExampleCredits');
    expect(buy, isNot(contains('export const buyAssistCredits')));
  });
}
