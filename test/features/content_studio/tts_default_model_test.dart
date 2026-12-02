// TTS 모델 id를 모델 표 한 곳에서만 적는다(정리 잡 반복 172).
//
// ElevenLabs 기본 모델 `'eleven_multilingual_v2'`가 패롯 수 세기·모델 이름
// 보여 주기·고르개 표시 **세 곳에 손으로** 적혀 있었다(Gemini는 이미
// `defaultGeminiTtsModelId` 하나였다). 한 곳만 바뀌면 고르개는 A를 가리키는데
// 패롯 수는 B로 세고, 서버는 또 기본값으로 만든다.
//
// 실행: flutter test test/features/content_studio/tts_default_model_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/content-studio/tts/domain/models/tts_elevenlabs_models.dart';
import 'package:parrokit/features/content-studio/tts/domain/models/tts_gemini_models.dart';

const _modelFiles = {
  'lib/features/content-studio/tts/domain/models/tts_elevenlabs_models.dart',
  'lib/features/content-studio/tts/domain/models/tts_gemini_models.dart',
};

/// 그 자리에 올 수 있는 모델 id 글자(틀린 이름까지).
final _modelIdLiteral =
    RegExp(r"'(eleven_[a-z0-9_]+|gemini-[a-z0-9.-]*tts[a-z0-9.-]*)'");

String _code(String path) => File(path)
    .readAsLinesSync()
    .where((line) => !line.trimLeft().startsWith('//'))
    .join('\n');

List<String> _dartFiles() => [
      for (final entity in Directory('lib').listSync(recursive: true))
        if (entity is File && entity.path.endsWith('.dart')) entity.path,
    ];

void main() {
  test('기본 모델은 고를 수 있는 모델 중 하나다', () {
    // 아니면 고르개에 아무것도 표시되지 않고 패롯 수는 첫 모델로 센다.
    expect(elevenLabsModels.map((m) => m.id), contains(defaultElevenLabsModelId));
    expect(geminiModels.map((m) => m.id), contains(defaultGeminiTtsModelId));
  });

  test('모델 표 밖에서 모델 id를 손으로 적지 않는다', () {
    final offenders = <String>[];
    for (final path in _dartFiles()) {
      if (_modelFiles.contains(path)) continue;
      for (final m in _modelIdLiteral.allMatches(_code(path))) {
        offenders.add('$path: ${m.group(0)}');
      }
    }
    expect(offenders, isEmpty);
  });

  test('모델 표 안에서도 기본 모델 선언은 한 줄이다', () {
    final source = _code(_modelFiles.first);
    expect(
        RegExp(r'const defaultElevenLabsModelId = ').allMatches(source).length,
        1);
  });

  // 이 검사의 꼴이 살아 있는지(반복 154·155의 교훈).
  test('위 검사가 모델 id 글자를 실제로 찾는다', () {
    expect(_modelIdLiteral.hasMatch("?? 'eleven_multilingual_v2'"), isTrue);
    expect(_modelIdLiteral.hasMatch("== 'eleven_multilingual_v3'"), isTrue);
    expect(_modelIdLiteral.hasMatch("?? 'gemini-3.8-flash-tts'"), isTrue);
    expect(_modelIdLiteral.hasMatch('defaultElevenLabsModelId'), isFalse);
    // 모델 표 안에는 실제로 있다 - 그러니 훑는 꼴이 맞다.
    expect(_modelIdLiteral.hasMatch(_code(_modelFiles.first)), isTrue);
    expect(_dartFiles(), containsAll(_modelFiles));
  });
}
