// 기기에 두는 내 문장의 앞뒤 공백(정리 잡 반복 571).
//
// `.trim()`을 하나씩 빼 봤더니 열두 곳 중 여덟 곳이 빠져도 이 저장소를 부르는
// 테스트가 다 통과했다. 테스트가 공백 붙은 글을 거의 주지 않았다.
// - 넣기·고치기에서 뜻·발음의 공백을 뗀다
// - 같은 문장 찾기는 기기에 공백 붙은 채 남은 옛 글도 같다고 본다
// - 공백뿐인 옛 기록은 읽을 때 버린다
// (`idFor`의 `trim`은 늘 공백 뗀 글로 불려서 같은 뜻이다.)
//
// 실행: flutter test test/core/content/my_sentence_trim_test.dart
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/my_sentence_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _key = 'parrokit.my_sentences.v1.guest';

Map<String, Object> _old(String id, String text) =>
    {'id': id, 'language': '영어', 'text': text};

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('넣을 때 뜻·발음의 앞뒤 공백을 뗀다', () async {
    expect(
        await MySentenceStore.add('guest',
            language: '영어',
            text: ' Hello ',
            translation: ' 안녕 ',
            pronunciation: ' 헬로 '),
        isTrue);
    final saved = (await MySentenceStore.load('guest')).single;
    expect([saved.text, saved.translation, saved.pronunciation],
        ['Hello', '안녕', '헬로']);
  });

  test('고칠 때 뜻·발음의 앞뒤 공백을 뗀다', () async {
    await MySentenceStore.add('guest', language: '영어', text: 'Hi');
    final id = (await MySentenceStore.load('guest')).single.id;
    expect(
        await MySentenceStore.update('guest', id,
            text: ' Hey ',
            language: '영어',
            translation: ' 이봐 ',
            pronunciation: ' 헤이 '),
        isTrue);
    final saved = (await MySentenceStore.load('guest')).single;
    expect([saved.text, saved.translation, saved.pronunciation],
        ['Hey', '이봐', '헤이']);
  });

  group('기기에 공백 붙은 채 남은 옛 글', () {
    setUp(() => SharedPreferences.setMockInitialValues({
          _key: jsonEncode([_old('old', ' Hello '), _old('other', 'Bye')]),
        }));

    test('찾기는 같은 문장으로 본다', () async {
      final found = await MySentenceStore.findByText('guest', '영어', 'Hello');
      expect(found?.id, 'old');
    });

    test('다른 문장을 그 글로 고치면 같은 문장이라 막는다', () async {
      expect(
          await MySentenceStore.update('guest', 'other',
              text: 'Hello', language: '영어'),
          isFalse);
    });
  });

  test('공백뿐인 옛 기록은 읽을 때 버린다', () async {
    SharedPreferences.setMockInitialValues({
      _key: jsonEncode([_old('blank', '   '), _old('ok', 'Fine')]),
    });
    expect((await MySentenceStore.load('guest')).map((s) => s.id), ['ok']);
  });
}
