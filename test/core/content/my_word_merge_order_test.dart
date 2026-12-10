// 로그인 계정의 내 단어는 서버 단어와 이 기기에만 남은 단어를 합쳐
// **오래된 순**으로 돌려준다(정리 잡 반복 559).
//
// 그 정렬을 거꾸로 뒤집어도 `my_word_store`를 부르는 테스트 31개 파일이 다
// 통과했다. 서버 것을 앞에, 기기 것을 뒤에 그대로 붙여도 마찬가지다. 깨지면
// 서버 저장이 실패해 기기에 남은 단어가 목록 맨 끝으로 밀리거나 단어장
// 차례가 거꾸로 된다.
//
// 실행: flutter test test/core/content/my_word_merge_order_test.dart
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/my_word_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 목록만 돌려주는 가짜 서버.
class _Cloud implements WordCloud {
  _Cloud(this.words);

  final List<MyWord> words;

  @override
  Future<List<MyWord>> load(String ownerId) async => words;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('${invocation.memberName}은 쓰지 않는다');
}

MyWord _word(String id, String word, DateTime? addedAt) =>
    MyWord(id: id, language: '영어', word: word, addedAt: addedAt);

void main() {
  tearDown(() => MyWordStore.cloud = null);

  test('서버 단어와 기기에만 남은 단어를 섞어 오래된 순으로', () async {
    // 기기: 서버 저장이 실패해 남은 두 단어(하나는 서버에도 있다).
    SharedPreferences.setMockInitialValues({
      'parrokit.my_words.v1.me': jsonEncode([
        _word('d1', 'apple', DateTime(2026, 12, 1)).toJson(),
        _word('d4', 'dance', DateTime(2026, 12, 3)).toJson(),
        _word('dup', 'Banana ', DateTime(2026, 12, 9)).toJson(),
      ]),
    });
    MyWordStore.cloud = _Cloud([
      _word('s2', 'banana', DateTime(2026, 12, 2)),
      _word('s3', 'cherry', DateTime(2026, 12, 4)),
    ]);

    final words = await MyWordStore.load('me');

    // 서버에도 있는 banana는 서버 것 하나만(기기 쪽 'Banana '는 같은 단어).
    expect(words.map((w) => w.id), ['d1', 's2', 'd4', 's3']);
  });

  test('언제 넣었는지 모르는 단어는 맨 앞', () async {
    SharedPreferences.setMockInitialValues({
      'parrokit.my_words.v1.me': jsonEncode([
        _word('old', 'old', null).toJson(),
      ]),
    });
    MyWordStore.cloud = _Cloud([
      _word('s1', 'new', DateTime(2026, 12, 2)),
    ]);

    expect((await MyWordStore.load('me')).map((w) => w.id), ['old', 's1']);
  });
}
