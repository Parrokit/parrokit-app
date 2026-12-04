// 백업에서 되돌릴 때 글·언어의 앞뒤 공백(정리 잡 반복 572).
//
// `importStudyData`의 `.trim()` 넷을 하나씩 빼도 이 함수를 부르는 테스트가 다
// 통과했다. 문장·단어 글은 받는 저장소(`add`)가 다시 공백을 떼지만 **언어는
// 떼지 않는다.** 빠지면 백업 파일의 `' 영어 '`가 그대로 언어가 되어, 되돌린
// 문장·단어가 '영어' 탭에 안 보이는 딴 언어로 들어간다.
//
// 실행: flutter test test/core/content/study_import_trim_test.dart
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/my_sentence_store.dart';
import 'package:parrokit/core/content/my_word_store.dart';
import 'package:parrokit/core/content/study_data_transfer.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _file(
        {List<Map<String, Object>> sentences = const [],
        List<Map<String, Object>> words = const []}) =>
    jsonEncode({'version': 1, 'sentences': sentences, 'words': words});

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    MySentenceStore.cloud = null;
    MyWordStore.cloud = null;
  });

  test('언어 칸의 공백을 떼어 제 언어로 넣는다', () async {
    final count = await importStudyData(
        'guest',
        _file(sentences: [
          {'language': ' 영어 ', 'text': ' Hello '},
        ], words: [
          {'language': ' 영어 ', 'word': ' apple '},
        ]));
    expect(count, (sentences: 1, words: 1));
    expect((await MySentenceStore.loadFor('guest', '영어')).single.text, 'Hello');
    expect((await MyWordStore.loadFor('guest', '영어')).single.word, 'apple');
  });

  test('공백뿐인 언어·글은 건너뛰고 세지 않는다', () async {
    final count = await importStudyData(
        'guest',
        _file(sentences: [
          {'language': '   ', 'text': 'Hello'},
          {'language': '영어', 'text': '   '},
        ], words: [
          {'language': '   ', 'word': 'apple'},
          {'language': '영어', 'word': '   '},
        ]));
    expect(count, (sentences: 0, words: 0));
    expect(await MySentenceStore.load('guest'), isEmpty);
    expect(await MyWordStore.load('guest'), isEmpty);
  });
}
