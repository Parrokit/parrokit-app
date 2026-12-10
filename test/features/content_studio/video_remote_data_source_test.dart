// 영상 만들기 요청 길(정리 잡 반복 208, `video_remote_data_source` 커버리지 0 / 49줄).
//
// 패롯이 가장 많이 깎이는 길이다. 서버가 깎게(serverCharge) 하고, **고른 모델을
// `modelId`로** 보낸다 - 전에는 `model`만 보내서 무엇을 골라도 서버 기본값(Lite)으로
// 만들어졌다(값은 비싼 모델로 보였는데). 장면 설명과 대사를 한 프롬프트로 묶는다.
//
// 실행: flutter test test/features/content_studio/video_remote_data_source_test.dart
import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/content-studio/video/data/data_sources/video_remote_data_source.dart';
import 'package:parrokit/features/content-studio/video/domain/models/video_generation_models.dart';

class _Functions extends Fake implements FirebaseFunctions {
  final sent = <String, Map<String, dynamic>>{};
  final answers = <String, Object>{};
  Object? error;

  @override
  HttpsCallable httpsCallable(String name, {HttpsCallableOptions? options}) =>
      _Callable(this, name);
}

class _Callable extends Fake implements HttpsCallable {
  _Callable(this.functions, this.name);
  final _Functions functions;
  final String name;

  @override
  Future<HttpsCallableResult<T>> call<T>([dynamic parameters]) async {
    functions.sent[name] =
        parameters == null ? {} : Map<String, dynamic>.from(parameters as Map);
    if (functions.error != null) throw functions.error!;
    return _Result<T>(functions.answers[name] as T);
  }
}

class _Result<T> extends Fake implements HttpsCallableResult<T> {
  _Result(this.data);
  @override
  final T data;
}

void main() {
  late _Functions functions;
  late VideoRemoteDataSource source;

  setUp(() {
    functions = _Functions()
      ..answers['generateVideo'] = <String, dynamic>{'operationName': 'op-1'};
    source = VideoRemoteDataSource(functions: functions);
  });

  Future<String> prompt(
      {required String dialogue, required String scene}) async {
    await source.generateVideo(
        dialogue: dialogue, scenePrompt: scene, ratio: '9:16');
    return functions.sent['generateVideo']!['prompt'] as String;
  }

  test('서버가 깎게 하고 고른 모델을 modelId로도 보낸다', () async {
    final op = await source.generateVideo(
      dialogue: 'Hi',
      scenePrompt: 'cafe',
      ratio: '16:9',
      duration: 8,
      model: 'veo-3.1-generate-preview',
      resolution: '1080p',
    );
    expect(op, 'op-1');
    final sent = functions.sent['generateVideo']!;
    expect(sent['serverCharge'], isTrue);
    expect(sent['modelId'], 'veo-3.1-generate-preview');
    expect(sent['model'], 'veo-3.1-generate-preview');
    expect(sent['aspectRatio'], '16:9');
    expect(sent['duration'], 8);
    expect(sent['resolution'], '1080p');
    expect(sent['debug'], isFalse);
  });

  test('모델을 안 고르면 Lite, 길이는 5초, 720p', () async {
    await source.generateVideo(dialogue: '', scenePrompt: 's', ratio: '9:16');
    final sent = functions.sent['generateVideo']!;
    expect(sent['modelId'], veo31LiteModelId);
    expect(sent['duration'], 5);
    expect(sent['resolution'], '720p');
  });

  group('프롬프트 묶기', () {
    test('장면과 대사를 빈 줄로 잇고, 대사는 그대로 쓰라고 적는다', () async {
      expect(await prompt(dialogue: 'A: hi\nB: yo', scene: '  cafe at night '),
          'cafe at night\n\n대화는 아래 영어 스크립트를 정확히 그대로 사용해야 한다:\nA: hi\nB: yo');
    });

    test('장면만 / 대사만 / 둘 다 비면', () async {
      expect(await prompt(dialogue: '  ', scene: 'park'), 'park');
      expect(await prompt(dialogue: 'hi', scene: ''),
          '대화는 아래 영어 스크립트를 정확히 그대로 사용해야 한다:\nhi');
      expect(await prompt(dialogue: '', scene: '   '), '');
    });

    // 빈칸만 든 장면(정리 잡 반복 892). 위 테스트는 장면이 빈칸뿐일 때 대사가 없어서
    // 장면 쪽 `.isNotEmpty` 앞 `.trim()`을 빼도 통과했다 - 그러면 빈 장면이 한 칸으로
    // 들어가 프롬프트가 빈 줄 둘로 시작한다.
    test('장면이 빈칸뿐이면 대사만 보낸다', () async {
      expect(await prompt(dialogue: 'hi', scene: '   '),
          '대화는 아래 영어 스크립트를 정확히 그대로 사용해야 한다:\nhi');
    });
  });

  test('만들기가 실패하면 까닭을 담아 던진다', () async {
    functions.error = Exception('quota');
    await expectLater(
        source.generateVideo(dialogue: '', scenePrompt: 's', ratio: '9:16'),
        throwsA(isA<Exception>().having((e) => e.toString(), 'message',
            allOf(contains('Failed to generate video'), contains('quota')))));
  });

  test('진행 묻기는 이름을 보내고 답을 그대로 돌려준다', () async {
    functions.answers['getVideoOperationStatus'] = <String, dynamic>{
      'done': true,
      'videoUrl': 'u',
    };
    expect(await source.checkVideoOperation('op-1'),
        {'done': true, 'videoUrl': 'u'});
    expect(
        functions.sent['getVideoOperationStatus'], {'operationName': 'op-1'});
  });

  group('최근 만든 영상', () {
    test('id가 없거나 맵이 아닌 것은 뺀다', () async {
      functions.answers['listVideoGenerations'] = <String, dynamic>{
        'items': [
          {'generationId': 'g1', 'prompt': 'p'},
          {'generationId': ''},
          'not a map',
          {'prompt': 'no id'},
        ],
      };
      final records = await source.listRecentVideoGenerations();
      expect([for (final r in records) r.generationId], ['g1']);
    });

    test('목록이 아니면 빈 목록', () async {
      functions.answers['listVideoGenerations'] = <String, dynamic>{
        'items': null
      };
      expect(await source.listRecentVideoGenerations(), isEmpty);
    });
  });
}
