// 내 단어 예문의 개수 한도와 자리 범위 - 딱 경계에서(정리 잡 반복 589).
//
// `>=`를 `>`로 바꿔도 이 저장소를 부르는 테스트가 다 통과한 곳들이다.
// - 예문이 이미 [examplesMaxCount]개면 더하지 않는다. `>`면 열한 번째를 받아
//   잘라 낸 뒤 '됐다'고 돌려준다(화면은 더해진 줄 안다)
// - 자리 번호가 딱 예문 개수면 범위 밖이다. `>`면 빼기·고치기가 터진다
//
// 실행: flutter test test/core/content/my_word_bounds_test.dart
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/my_word_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => MyWordStore.cloud = null);

  Future<void> seed(int count) async {
    SharedPreferences.setMockInitialValues({
      'parrokit.my_words.v1.guest': jsonEncode([
        MyWord(
          id: 'w1',
          language: '영어',
          word: 'apple',
          examples: [
            for (var i = 0; i < count; i++) WordExample(text: '예문 $i'),
          ],
        ).toJson(),
      ]),
    });
  }

  Future<List<String>> examples() async => [
        for (final e
            in (await MyWordStore.loadFor('guest', '영어')).single.examples)
          e.text
      ];

  test('예문이 이미 한도만큼이면 더하지 않고 그렇다고 돌려준다', () async {
    await seed(examplesMaxCount);
    expect(
        await MyWordStore.addExample(
            'guest', 'w1', const WordExample(text: '새 예문')),
        isFalse);
    expect(await examples(), hasLength(examplesMaxCount));
    expect(await examples(), isNot(contains('새 예문')));
  });

  test('하나 모자라면 더한다', () async {
    await seed(examplesMaxCount - 1);
    expect(
        await MyWordStore.addExample(
            'guest', 'w1', const WordExample(text: '새 예문')),
        isTrue);
    expect((await examples()).last, '새 예문');
  });

  test('자리 번호가 딱 예문 개수면 빼지도 고치지도 않는다(터지지 않는다)', () async {
    await seed(2);
    expect(await MyWordStore.removeExample('guest', 'w1', 2), isFalse);
    expect(
        await MyWordStore.updateExample(
            'guest', 'w1', 2, const WordExample(text: 'x')),
        isFalse);
    expect(await examples(), ['예문 0', '예문 1']);

    // 마지막 자리는 된다.
    expect(await MyWordStore.removeExample('guest', 'w1', 1), isTrue);
    expect(await examples(), ['예문 0']);
  });
}
