// 예문을 적어 두는 길이 **한 곳**이다(정리 잡 반복 118).
//
// 전에는 이 열여덟 줄이 더하기·빼기·바꾸기 셋에 글자까지 같게 있었다.
// 한 곳만 `revision.value++`를 빠뜨리면 **그 동작만 화면에 바로 안 보이고**
// (앱을 다시 열어야 보인다), 기기 갈래를 빠뜨리면 기기에 둔 낱말의 예문이
// **조용히 안 저장된다.**
//
// 실행: flutter test test/core/content/word_example_save_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/my_word_store.dart';
import 'package:shared_preferences/shared_preferences.dart';


/// 목록은 돌려주지만 **예문 저장은 터지는** 가짜 서버.
class _FailingExamplesCloud implements WordCloud {
  _FailingExamplesCloud(this.words);

  final List<MyWord> words;

  @override
  Future<List<MyWord>> load(String ownerId) async => words;

  @override
  Future<void> setExamples(String id, List<WordExample> examples) async =>
      throw StateError('서버가 막혔다');

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('${invocation.memberName}은 쓰지 않는다');
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<String> seed() async {
    await MyWordStore.add('guest',
        language: '영어',
        word: 'projection',
        examples: const [WordExample(text: '첫 예문')]);
    return (await MyWordStore.loadFor('guest', '영어')).single.id;
  }

  Future<List<String>> examples() async =>
      (await MyWordStore.loadFor('guest', '영어'))
          .single
          .examples
          .map((e) => e.text)
          .toList();

  // 화면은 revision을 보고 다시 읽는다. 셋 다 올려야 한다.
  group('셋 다 기기에 적고 revision을 올린다', () {
    test('더하기', () async {
      final id = await seed();
      final before = MyWordStore.revision.value;

      expect(
          await MyWordStore.addExample(
              'guest', id, const WordExample(text: '두 번째')),
          isTrue);

      expect(await examples(), ['첫 예문', '두 번째']);
      expect(MyWordStore.revision.value, greaterThan(before));
    });

    test('빼기', () async {
      final id = await seed();
      final before = MyWordStore.revision.value;

      expect(await MyWordStore.removeExample('guest', id, 0), isTrue);

      expect(await examples(), isEmpty);
      expect(MyWordStore.revision.value, greaterThan(before));
    });

    test('바꾸기', () async {
      final id = await seed();
      final before = MyWordStore.revision.value;

      expect(
          await MyWordStore.updateExample(
              'guest', id, 0, const WordExample(text: '고친 예문')),
          isTrue);

      expect(await examples(), ['고친 예문']);
      expect(MyWordStore.revision.value, greaterThan(before));
    });
  });

  // 막는 갈래는 공용 길에 닿기 전이다. 그때는 아무것도 안 바뀌어야 한다.
  test('막힌 때는 적지도 올리지도 않는다', () async {
    final id = await seed();
    final before = MyWordStore.revision.value;

    expect(await MyWordStore.addExample('guest', id, const WordExample(text: '  ')),
        isFalse);
    expect(await MyWordStore.addExample('guest', id, const WordExample(text: '첫 예문')),
        isFalse, reason: '같은 예문은 더하지 않는다');
    expect(await MyWordStore.removeExample('guest', id, 7), isFalse);
    expect(
        await MyWordStore.updateExample(
            'guest', 'no-such', 0, const WordExample(text: 'x')),
        isFalse);

    expect(await examples(), ['첫 예문']);
    expect(MyWordStore.revision.value, before);
  });

  // 기기에 없고 로그인했으면 서버에 적는다. 서버가 터지면 false이고
  // revision도 올라가지 않아야 한다 - 올리면 화면이 '저장됐다'는 듯이 다시
  // 읽는다.
  test('서버가 터지면 false이고 revision도 안 올라간다', () async {
    final word = MyWord(
      id: 'w1',
      language: '영어',
      word: 'projection',
      examples: const [WordExample(text: '첫 예문')],
    );
    MyWordStore.cloud = _FailingExamplesCloud([word]);
    addTearDown(() => MyWordStore.cloud = null);
    final before = MyWordStore.revision.value;

    expect(
        await MyWordStore.addExample('me', 'w1', const WordExample(text: '두 번째')),
        isFalse);
    expect(MyWordStore.revision.value, before);
  });

  group('손으로 적어 둔 곳이 없다', () {
    final source = File('lib/core/content/my_word_store.dart')
        .readAsLinesSync()
        .where((line) => !line.trimLeft().startsWith('//') &&
            !line.trimLeft().startsWith('///'))
        .join('\n');

    /// [head]로 시작하는 메서드 몸통만. 다음 static이나 클래스 끝까지 본다.
    String body(String head) {
      final at = source.indexOf(head);
      expect(at, greaterThan(0), reason: '$head을 찾지 못했다');
      final ends = [
        source.indexOf('\n  static ', at + head.length),
        source.indexOf('\n}', at + head.length),
      ].where((i) => i > 0);
      return source.substring(at, ends.isEmpty ? source.length : ends.reduce((a, b) => a < b ? a : b));
    }

    test('셋 다 공용 길로 끝난다', () {
      for (final head in [
        'static Future<bool> addExample(',
        'static Future<bool> removeExample(',
        'static Future<bool> updateExample(',
      ]) {
        final region = body(head);
        expect(region, contains('return _saveExamples(accountId, id, before, next);'),
            reason: head);
        // 제 손으로 적으면 안 된다.
        expect(region, isNot(contains('_saveDevice(')), reason: head);
        expect(region, isNot(contains('revision.value++')), reason: head);
      }
    });

    // 반복 309부터 _saveExamples는 뜻·비슷한 말·발음과 같은 _setOne에
    // 맡긴다. 세 가지(기기·서버·알림)는 이제 _setOne이 한다.
    test('공용 길은 한 곳이고 세 가지를 다 한다', () {
      expect('Future<bool> _saveExamples('.allMatches(source).length, 1);
      final region = body('static Future<bool> _saveExamples(');
      expect(region, contains('return _setOne('));
      // 기기 것이 아니라 받은 before를 바탕으로 한다
      expect(region, contains('onDevice: (_) => before.copyWith(examples: next)'));
      // 없고 로그인했으면 서버에
      expect(region, contains('onCloud: () => cloud!.setExamples(id, next)'));

      expect('Future<bool> _setOne('.allMatches(source).length, 1);
      final one = body('static Future<bool> _setOne(');
      // 기기에 있으면 기기에
      expect(one, contains('await _saveDevice(accountId, device)'));
      // 둘 다 적은 뒤 화면을 깨운다
      expect('revision.value++'.allMatches(one).length, 2);
      // 서버가 터지면 false
      expect(one, contains('catch (_) {'));
    });

    test('뜻·비슷한 말·발음도 같은 길로 적는다(반복 309)', () {
      for (final (head, cloudCall) in [
        ('static Future<bool> setMeaning(', 'cloud!.setMeaning(id, clipped)'),
        ('static Future<bool> setSynonyms(', 'cloud!.setSynonyms(id, clipped)'),
        (
          'static Future<bool> setPronunciation(',
          'cloud!.setPronunciation(id, clipped)'
        ),
      ]) {
        final region = body(head);
        expect(region, contains('return _setOne('), reason: head);
        expect(region, contains(cloudCall), reason: head);
        expect(region, isNot(contains('_saveDevice(')), reason: head);
        expect(region, isNot(contains('revision.value++')), reason: head);
      }
    });
  });
}
