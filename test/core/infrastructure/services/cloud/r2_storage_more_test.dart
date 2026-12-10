// R2 저장소 길의 남은 갈래(정리 잡 반복 529).
//
// 올리기·받기·지우기 큰 길은 `r2_storage_service_test`가 본다. 남은 것:
// - 받을 자리에 이미 파일이 있으면 새 것으로 바꾼다. 받다 실패하면 원래 파일은
//   그대로 두고 반쯤 받은 `.part`도 남기지 않는다(다시 받기 전까지 옛 영상이
//   틀린다 - 깨진 영상보다 낫다)
// - 옛 공개 주소가 403이어도(404와 같이) 서명 주소로 한 번 더
// - 올리다 끊기면(연결·보내기 시간 초과) '네트워크가 불안정해서…', 그 밖은
//   '파일을 올리지 못했어요.'로 말한다. 오류 이름은 code에 싣는다
//
// 실행: flutter test test/core/infrastructure/services/cloud/r2_storage_more_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/infrastructure/services/cloud/r2_storage_service.dart';
import 'package:parrokit/core/infrastructure/services/cloud/user_file_storage.dart';

/// 서버 함수. 이름마다 답(또는 던질 것)을 정해 두고 부른 것을 적는다.
class _Functions extends Fake implements FirebaseFunctions {
  final answers = <String, Object Function(Map data)>{};
  final calls = <String>[];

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
    final data = Map<String, dynamic>.from(parameters as Map);
    functions.calls.add('$name ${jsonEncode(data)}');
    final answer = functions.answers[name];
    if (answer == null) throw StateError('$name 답을 안 정했다');
    final result = answer(data);
    if (result is Exception) throw result;
    return _Result<T>(result as T);
  }
}

class _Result<T> extends Fake implements HttpsCallableResult<T> {
  _Result(this.data);
  @override
  final T data;
}

/// HTTP. 주소마다 상태 코드와 몸을 정해 두고 받은 요청을 적는다.
class _Http implements HttpClientAdapter {
  final routes = <String, (int, String)>{};
  final requests = <String>[];

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    if (requestStream != null) await requestStream.drain<void>();
    requests.add(
        '${options.method} ${options.uri} ${options.headers[Headers.contentTypeHeader] ?? ''}');
    final (status, body) = routes[options.uri.toString()] ?? (404, 'missing');
    return ResponseBody.fromString(body, status);
  }

  @override
  void close({bool force = false}) {}
}

/// 정해 둔 Dio 오류로 터지는 HTTP.
class _Broken implements HttpClientAdapter {
  _Broken(this.type);
  final DioExceptionType type;

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    throw DioException(requestOptions: options, type: type);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _Functions functions;
  late _Http http;
  late R2StorageService r2;
  late Directory dir;

  setUp(() async {
    functions = _Functions();
    http = _Http();
    r2 = R2StorageService(
        functions: functions, dio: Dio()..httpClientAdapter = http);
    dir = await Directory.systemTemp.createTemp('r2_more');
    functions.answers['r2SignDownload'] = (_) => {'url': 'https://r2/get'};
  });

  tearDown(() => dir.delete(recursive: true));

  group('받기', () {
    test('받을 자리에 파일이 있으면 새 것으로 바꾼다', () async {
      final dest = File('${dir.path}/v.mp4')..writeAsStringSync('old');
      http.routes['https://r2/get'] = (200, 'new');
      await r2.downloadToFile(path: 'users/u1/v.mp4', destination: dest);
      expect(dest.readAsStringSync(), 'new');
      expect(File('${dest.path}.part').existsSync(), isFalse);
    });

    test('받다 실패하면 원래 파일은 그대로, .part는 안 남긴다', () async {
      final dest = File('${dir.path}/v.mp4')..writeAsStringSync('old');
      http.routes['https://r2/get'] = (500, 'boom');
      await expectLater(
          r2.downloadToFile(path: 'users/u1/v.mp4', destination: dest),
          throwsA(isA<UserFileStorageException>()
              .having((e) => e.message, 'message', '파일을 받지 못했어요.')));
      expect(dest.readAsStringSync(), 'old');
      expect(File('${dest.path}.part').existsSync(), isFalse);
    });

    test('옛 공개 주소가 403이어도 서명 주소로 한 번 더', () async {
      http.routes['https://old/v'] = (403, 'denied');
      http.routes['https://r2/get'] = (200, 'fresh');
      final dest = File('${dir.path}/v.mp4');
      await r2.downloadToFile(
          url: 'https://old/v', path: 'users/u1/v.mp4', destination: dest);
      expect(dest.readAsStringSync(), 'fresh');
    });

    test('500이면 서명 주소로 다시 묻지 않는다', () async {
      http.routes['https://old/v'] = (500, 'boom');
      await expectLater(
          r2.downloadToFile(
              url: 'https://old/v',
              path: 'users/u1/v.mp4',
              destination: File('${dir.path}/v.mp4')),
          throwsA(isA<UserFileStorageException>()));
      expect(functions.calls, isEmpty);
    });
  });

  // 조용히 지우기에 보내는 값(정리 잡 반복 899). 주소만 넘기는 길을 아무도 안 봐서
  // `url.isNotEmpty`를 `url.isEmpty`로 뒤집어도 통과했다. 주소만 넘기는 곳은 옛
  // 프로필 사진(`profile_edit_screen`)과 글 사진(`community_image_service`)이다 -
  // 뒤집히면 그 둘을 지울 때 주소 없이 빈 요청을 보낸다.
  group('조용히 지우기', () {
    test('주소만 알면 주소만, 경로만 알면 경로만 보낸다', () async {
      functions.answers['r2DeleteObject'] = (_) => {'deleted': true};
      expect(await r2.deleteQuietly(url: 'https://r2/old.jpg'), isTrue);
      expect(await r2.deleteQuietly(path: 'users/u1/a.jpg'), isTrue);
      expect(functions.calls, [
        'r2DeleteObject {"url":"https://r2/old.jpg"}',
        'r2DeleteObject {"path":"users/u1/a.jpg"}',
      ]);
    });

    test('둘 다 비었으면 묻지 않고 거짓', () async {
      expect(await r2.deleteQuietly(path: '', url: ''), isFalse);
      expect(functions.calls, isEmpty);
    });
  });

  group('올리다 끊기면', () {
    Future<UserFileStorageException> uploadError(DioExceptionType type) async {
      functions.answers['r2SignUpload'] =
          (_) => {'uploadUrl': 'https://r2/put', 'contentType': 'video/mp4'};
      final broken = R2StorageService(
          functions: functions, dio: Dio()..httpClientAdapter = _Broken(type));
      try {
        await broken.uploadBytes(Uint8List.fromList([1, 2]),
            path: 'users/u1/a');
      } on UserFileStorageException catch (e) {
        return e;
      }
      throw TestFailure('던지지 않았다');
    }

    test('연결이 안 되거나 보내다 시간이 넘으면 네트워크 말', () async {
      for (final type in [
        DioExceptionType.connectionError,
        DioExceptionType.sendTimeout
      ]) {
        final e = await uploadError(type);
        expect(e.message, '네트워크가 불안정해서 올리지 못했어요.', reason: '$type');
        expect(e.code, type.name);
      }
    });

    test('그 밖은 올리지 못했다는 말', () async {
      final e = await uploadError(DioExceptionType.receiveTimeout);
      expect(e.message, '파일을 올리지 못했어요.');
      expect(
          functions.calls.where((c) => c.startsWith('r2FinishUpload')), isEmpty,
          reason: '마무리를 부르지 않는다');
    });
  });
}
