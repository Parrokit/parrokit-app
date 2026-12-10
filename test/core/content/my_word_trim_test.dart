// 내 단어의 앞뒤 공백(정리 잡 반복 574).
//
// `my_word_store.dart`의 `.trim()`을 하나씩 빼 봤더니 일곱 곳이 빠져도 이
// 저장소를 부르는 테스트 서른두 파일이 다 통과했다. 테스트가 공백뿐인 글이나
// 공백 붙은 예문을 거의 주지 않았다.
//
// 실행: flutter test test/core/content/my_word_trim_test.dart
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/my_word_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    MyWordStore.cloud = null;
  });

  group('공백뿐인 글은 읽을 때 버린다', () {
    test('예문', () {
      expect(WordExample.fromJson({'text': '   '}), isNull);
      expect(WordExample.fromJson({'text': ' ok '})?.text, ' ok ');
    });

    test('단어', () {
      expect(MyWord.fromJson({'id': 'w', 'language': '영어', 'word': '   '}),
          isNull);
    });

    test('예전 한 칸 예문', () {
      final word = MyWord.fromJson(
          {'id': 'w', 'language': '영어', 'word': 'apple', 'example': '   '});
      expect(word!.examples, isEmpty);
    });

    test('예문 하나만 넘기는 생성자', () {
      expect(
          MyWord(id: 'w', language: '영어', word: 'apple', example: '   ')
              .examples,
          isEmpty);
    });
  });

  group('예문 더하기는 공백만 다른 같은 예문을 막는다', () {
    Future<void> seed(String example) async {
      SharedPreferences.setMockInitialValues({
        'parrokit.my_words.v1.guest': jsonEncode([
          MyWord(
            id: 'w1',
            language: '영어',
            word: 'apple',
            examples: [WordExample(text: example)],
          ).toJson(),
        ]),
      });
    }

    test('저장된 쪽에 공백이 붙어 있어도', () async {
      await seed(' An apple a day ');
      expect(
          await MyWordStore.addExample(
              'guest', 'w1', const WordExample(text: 'An apple a day')),
          isFalse);
    });

    test('새로 넣는 쪽에 공백이 붙어 있어도', () async {
      await seed('An apple a day');
      expect(
          await MyWordStore.addExample(
              'guest', 'w1', const WordExample(text: ' An apple a day ')),
          isFalse);
    });
  });

  test('공백뿐인 예문 칸에 뜻만 적었으면 그 칸을 짚는다', () {
    expect(wordExampleMissingTextAt(['ok', '   '], ['', '뜻']), 2);
    expect(wordExampleMissingTextAt(['ok', '   '], ['', '   ']), isNull);
  });

  // 주제 칸(정리 잡 반복 623). 비었거나 없으면 '내 단어'로 읽는다. 그 확인을
  // 뒤집어도(`isEmpty` → `isNotEmpty`) 다 통과했다 - 그러면 적어 둔 주제가
  // 모두 '내 단어'로 바뀌고, 빈 주제는 빈 채로 남는다.
  test('주제는 적어 둔 대로, 비었거나 없으면 내 단어로 읽는다', () {
    MyWord read(Map<String, Object> extra) => MyWord.fromJson(
        {'id': 'w', 'language': '영어', 'word': 'apple', ...extra})!;
    expect(read({'topic': '여행'}).topic, '여행');
    expect(read({'topic': ''}).topic, '내 단어');
    expect(read({}).topic, '내 단어');
  });
}
