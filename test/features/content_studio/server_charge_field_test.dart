// 서버가 패롯을 깎는 요청의 칸 이름을 서버와 맞춘다(정리 잡 반복 176).
//
// 서버는 요청의 `serverCharge`가 true일 때만 깎는다. 없으면 '옛 앱'으로 보고 0을
// 깎는데, 지금 앱은 스스로 깎지 않는다 - **이름이 틀리면 공짜로 만들어진다.**
// 영상·음성·자막 세 요청이 이 이름을 손으로 적고 있었고, 서버와 맞추는 테스트가
// 없었다.
//
// 실행: flutter test test/features/content_studio/server_charge_field_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/content-studio/shared/server_charge.dart';

const _declarationFile =
    'lib/features/content-studio/shared/server_charge.dart';

/// 앱 요청 파일 → 그 요청이 부르는 서버 함수, 그 함수가 있는 서버 파일.
const _requests = {
  'lib/features/content-studio/video/data/data_sources/video_remote_data_source.dart':
      ('generateVideo', 'functions/src/contentStudioAi.ts'),
  'lib/features/content-studio/tts/data/data_sources/tts_remote_data_source.dart':
      ('generateTts', 'functions/src/contentStudioAi.ts'),
  'lib/features/content-studio/captioning/data/services/remote_caption_draft_service.dart':
      ('generateCaptions', 'functions/src/captioningAi.ts'),
};

/// 그 자리에 올 수 있는 칸 이름 글자(틀린 이름까지).
final _fieldLiteral =
    RegExp(r"'(serverCharge[A-Za-z]*|charged[A-Z][A-Za-z]*)'");

String _code(String path) => File(path)
    .readAsLinesSync()
    .where((line) => !line.trimLeft().startsWith('//'))
    .join('\n');

/// 서버 파일에서 [function] 본문(다음 `export const`까지).
String _serverFunction(String path, String function) {
  final source = File(path).readAsStringSync();
  final at = source.indexOf('export const $function ');
  if (at < 0) throw StateError('$path에서 $function을 못 찾았다');
  final next = source.indexOf('export const ', at + 1);
  return source.substring(at, next < 0 ? source.length : next);
}

void main() {
  test('세 요청이 서버가 읽는 이름으로 깎으라고 보낸다', () {
    _requests.forEach((appFile, target) {
      final (function, serverFile) = target;
      final app = _code(appFile);
      expect(app, matches(RegExp("httpsCallable\\(\\s*'$function'")),
          reason: appFile);
      // 앱은 상수 이름으로, 서버는 그 값으로 적는다.
      expect(app, contains('serverChargeField: true'), reason: appFile);
      expect(_serverFunction(serverFile, function),
          contains('request.data?.$serverChargeField === true'),
          reason: '$function이 이 이름으로 깎을지 정한다');
    });
  });

  test('음성·자막은 서버가 깎은 양을 같은 이름으로 돌려준다', () {
    // 앱은 이 칸으로 깎인 양을 보여 주고 지갑을 고친다.
    for (final function in ['generateTts', 'generateCaptions']) {
      final entry = _requests.entries.firstWhere((e) => e.value.$1 == function);
      expect(_code(entry.key), contains('data[chargedParrotsField]'));
      expect(_serverFunction(entry.value.$2, function),
          contains('$chargedParrotsField:'),
          reason: function);
    }
  });

  test('앱은 이 칸 이름을 손으로 적지 않는다', () {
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
  test('위 검사가 이름을 실제로 찾는다', () {
    expect(_fieldLiteral.hasMatch("'serverCharge': true"), isTrue);
    expect(_fieldLiteral.hasMatch("'serverCharges': true"), isTrue);
    expect(_fieldLiteral.hasMatch("data['chargedParrot']"), isTrue);
    expect(_fieldLiteral.hasMatch('serverChargeField: true'), isFalse);
    expect(_fieldLiteral.hasMatch(_code(_declarationFile)), isTrue);
    // 서버 함수 본문을 다음 함수 앞에서 끊는다.
    final tts =
        _serverFunction('functions/src/contentStudioAi.ts', 'generateTts');
    expect(tts, isNot(contains('export const generateVideo ')));
  });
}
