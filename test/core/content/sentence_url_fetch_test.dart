// 주소로 문장 파일 내려받기의 실패 갈래(정리 잡 반복 515).
//
// 주소 바꾸기·내용 읽기·아이클라우드 찾기는 `sentence_url_import_test`가 본다.
// 남은 것: 200이 아니면 실패로 던진다(받은 오류 페이지를 문장 파일로 읽지
// 않게). 5MB까지만 받는다(딱 5MB는 된다). 아이클라우드가 https가 아닌 파일
// 주소를 주면 거절한다. 밖에서 받은 연결은 닫지 않는다(부른 쪽이 또 쓴다).
// 예외를 글로 바꾸면 그대로 사용자에게 보일 말이다.
//
// 실행: flutter test test/core/content/sentence_url_fetch_test.dart
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:parrokit/core/content/sentence_url_import.dart';

/// 닫혔는지 적는 연결.
class _Client extends http.BaseClient {
  _Client(this.inner);
  final http.Client inner;
  bool closed = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) =>
      inner.send(request);

  @override
  void close() => closed = true;
}

void main() {
  final plain = Uri.parse('https://example.com/a.csv');

  test('200이 아니면 받은 것을 돌려주지 않고 실패로 던진다', () async {
    final client = MockClient(
        (_) async => http.Response.bytes(utf8.encode('<html>없음</html>'), 404));
    await expectLater(
        SentenceUrlImport.fetch(plain, client: client),
        throwsA(isA<http.ClientException>()
            .having((e) => e.message, 'message', 'status 404')
            .having((e) => e.uri, 'uri', plain)));
  });

  test('딱 5MB는 받고, 넘으면 너무 크다고 한다', () async {
    var size = SentenceUrlImport.maxBytes;
    final client =
        MockClient((_) async => http.Response.bytes(Uint8List(size), 200));
    expect(await SentenceUrlImport.fetch(plain, client: client),
        hasLength(SentenceUrlImport.maxBytes));
    size = SentenceUrlImport.maxBytes + 1;
    await expectLater(
        SentenceUrlImport.fetch(plain, client: client),
        throwsA(isA<SentenceUrlException>().having(
            (e) => e.message, 'message', '파일이 너무 커요. 5MB까지 가져올 수 있어요.')));
  });

  test('아이클라우드가 https가 아닌 파일 주소를 주면 거절한다', () async {
    final share = Uri.parse('https://www.icloud.com/iclouddrive/abc#a');
    final requests = <Uri>[];
    final client = MockClient((request) async {
      requests.add(request.url);
      return http.Response(
          jsonEncode({
            'results': [
              {
                'rootRecord': {
                  'fields': {
                    'fileContent': {
                      'value': {'downloadURL': 'http://plain.example/f'}
                    }
                  }
                }
              }
            ]
          }),
          200);
    });
    await expectLater(
        SentenceUrlImport.fetch(share, client: client),
        throwsA(isA<SentenceUrlException>()
            .having((e) => e.message, 'message', contains('아이클라우드 링크'))));
    expect(requests, hasLength(1), reason: 'http 주소로 내려받으러 가지 않는다');
  });

  test('아이클라우드 찾기가 200이 아니면 같은 안내로 실패한다', () async {
    final share = Uri.parse('https://www.icloud.com/iclouddrive/abc#a');
    // 몸은 멀쩡해 보여도 200이 아니면 믿지 않는다. 빈 몸이면 어차피 읽다
    // 터져서, 상태를 보는지 가려내려면 읽을 수 있는 몸을 준다.
    final requests = <Uri>[];
    final client = MockClient((request) async {
      requests.add(request.url);
      return http.Response(
          jsonEncode({
            'results': [
              {
                'rootRecord': {
                  'fields': {
                    'fileContent': {
                      'value': {'downloadURL': 'https://cdn.example/f'}
                    }
                  }
                }
              }
            ]
          }),
          500);
    });
    await expectLater(
        SentenceUrlImport.fetch(share, client: client),
        throwsA(isA<SentenceUrlException>()
            .having((e) => e.message, 'message', contains('아이클라우드 링크'))));
    expect(requests, hasLength(1));
  });

  test('밖에서 받은 연결은 성공해도 실패해도 닫지 않는다', () async {
    final ok = _Client(MockClient((_) async => http.Response('a,b', 200)));
    await SentenceUrlImport.fetch(plain, client: ok);
    expect(ok.closed, isFalse);

    final bad = _Client(MockClient((_) async => http.Response('', 500)));
    await expectLater(SentenceUrlImport.fetch(plain, client: bad),
        throwsA(isA<http.ClientException>()));
    expect(bad.closed, isFalse);
  });

  test('예외를 글로 바꾸면 사용자에게 보일 말 그대로다', () {
    const e = SentenceUrlException('https로 시작하는 주소만 쓸 수 있어요.');
    expect(e.toString(), 'https로 시작하는 주소만 쓸 수 있어요.');
    expect('$e', isNot(contains('SentenceUrlException')));
  });
}
