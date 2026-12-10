// 저장한 문장을 고칠 수 있다(5차, 사용자 요청).

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/default_conversation_sentences.dart';
import 'package:parrokit/core/content/my_sentence_store.dart';
import 'package:parrokit/features/collection/shell/presentation/widgets/sentence_collection_preview.dart';
import 'package:shared_preferences/shared_preferences.dart';

DefaultConversationSentence _sentence(String text) =>
    DefaultConversationSentence(
      id: 'my-영어-1',
      language: '영어',
      text: text,
      translation: '뜻',
      pronunciation: '발음',
      topic: '내 문장',
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('고친 내용이 저장되고 id는 그대로다', () async {
    await MySentenceStore.add('guest',
        language: '영어', text: 'Helo there', translation: '안녕');
    final before = (await MySentenceStore.load('guest')).single;

    final ok = await MySentenceStore.update('guest', before.id,
        text: 'Hello there',
        language: '영어',
        pronunciation: '헬로 데어',
        translation: '안녕하세요');
    expect(ok, isTrue);

    final after = (await MySentenceStore.load('guest')).single;
    expect(after.id, before.id, reason: '연습 기록이 id로 묶여 있다');
    expect(after.text, 'Hello there');
    expect(after.pronunciation, '헬로 데어');
    expect(after.translation, '안녕하세요');
    expect(after.topic, before.topic);
  });

  test('같은 언어에 같은 문장이 있으면 고치지 않는다', () async {
    await MySentenceStore.add('guest', language: '영어', text: 'One');
    await MySentenceStore.add('guest', language: '영어', text: 'Two');
    final two = (await MySentenceStore.load('guest'))
        .firstWhere((s) => s.text == 'Two');

    expect(
        await MySentenceStore.update('guest', two.id,
            text: 'One', language: '영어'),
        isFalse);
    expect((await MySentenceStore.load('guest')).map((s) => s.text),
        containsAll(['One', 'Two']));
  });

  test('없는 문장이나 빈 글은 고치지 않는다', () async {
    expect(
        await MySentenceStore.update('guest', 'no-such',
            text: 'A', language: '영어'),
        isFalse);
    await MySentenceStore.add('guest', language: '영어', text: 'One');
    final one = (await MySentenceStore.load('guest')).single;
    expect(
        await MySentenceStore.update('guest', one.id,
            text: '   ', language: '영어'),
        isFalse);
  });

  test('못 고치는 까닭을 말해 준다', () {
    final before = _sentence('Hello');
    expect(
        sentenceEditBlockedReason(text: '  ', before: before), '문장을 적어 주세요.');
    expect(
        sentenceEditBlockedReason(
            text: 'Hello',
            before: before,
            pronunciation: '발음',
            translation: '뜻'),
        '바뀐 것이 없어요.');
    expect(
        sentenceEditBlockedReason(
            text: 'Hello!',
            before: before,
            pronunciation: '발음',
            translation: '뜻'),
        isNull);
  });

  // 앞뒤 빈칸만 다른 것(정리 잡 반복 885). 위 테스트는 빈칸 없는 값만 견줘서, 견주는
  // 여섯 자리의 `.trim()`을 빼도 통과했다 - 그러면 빈칸만 붙여도 '바뀐 것'으로 보아
  // 같은 글을 다시 저장하고, 옛 기록에 빈칸이 붙어 있으면 그대로 둬도 저장된다.
  test('앞뒤 빈칸만 다르면 바뀐 것이 없다(새 값 쪽, 옛 값 쪽 둘 다)', () {
    expect(
        sentenceEditBlockedReason(
            text: '  Hello  ',
            before: _sentence('Hello'),
            pronunciation: ' 발음 ',
            translation: ' 뜻 '),
        '바뀐 것이 없어요.');
    final paddedBefore = DefaultConversationSentence(
      id: 'my-영어-1',
      language: '영어',
      text: ' Hello ',
      translation: ' 뜻 ',
      pronunciation: ' 발음 ',
      topic: '내 문장',
    );
    expect(
        sentenceEditBlockedReason(
            text: 'Hello',
            before: paddedBefore,
            pronunciation: '발음',
            translation: '뜻'),
        '바뀐 것이 없어요.');
  });
  // 언어도 고친다(6차 반복 71, 사용자 요청). 보던 언어 탭으로 저장되므로,
  // 영어 탭에서 일본어 문장을 넣으면 영어로 들어갔다. 단어 쪽과 같은 결이다.
  group('언어 고치기', () {
    test('언어를 고치면 그 언어 목록으로 옮겨 간다', () async {
      await MySentenceStore.add('guest', language: '영어', text: 'ありがとう');
      final before = (await MySentenceStore.load('guest')).single;

      expect(
          await MySentenceStore.update('guest', before.id,
              text: 'ありがとう', language: '일본어'),
          isTrue);

      final after = (await MySentenceStore.load('guest')).single;
      expect(after.language, '일본어');
      // 연습 기록이 id로 묶여 있다.
      expect(after.id, before.id);
    });

    test('옮기려는 언어에 같은 문장이 있으면 막는다', () async {
      await MySentenceStore.add('guest', language: '일본어', text: 'Hello');
      await MySentenceStore.add('guest', language: '영어', text: 'Hello');
      final mine = (await MySentenceStore.load('guest'))
          .firstWhere((s) => s.language == '영어');

      expect(
          await MySentenceStore.update('guest', mine.id,
              text: 'Hello', language: '일본어'),
          isFalse);
      expect(
          (await MySentenceStore.load('guest'))
              .firstWhere((s) => s.id == mine.id)
              .language,
          '영어');
    });

    test('모르는 언어로는 옮기지 않는다', () async {
      await MySentenceStore.add('guest', language: '영어', text: 'Hello');
      final before = (await MySentenceStore.load('guest')).single;

      expect(
          await MySentenceStore.update('guest', before.id,
              text: 'Hello!', language: '클링온어'),
          isTrue);
      expect((await MySentenceStore.load('guest')).single.language, '영어');
    });

    // 언어만 바꿨을 때도 저장해야 한다. 이걸 안 세면 '바뀐 것이 없어요'가
    // 뜨고 옮길 수 없다.
    test('언어만 바꾼 것도 바뀐 것으로 센다', () {
      final before = _sentence('Hello');
      expect(
          sentenceEditBlockedReason(
              text: 'Hello',
              before: before,
              pronunciation: '발음',
              translation: '뜻',
              language: '일본어'),
          isNull);
      expect(
          sentenceEditBlockedReason(
              text: 'Hello',
              before: before,
              pronunciation: '발음',
              translation: '뜻',
              language: '영어'),
          '바뀐 것이 없어요.');
    });

    test('고치기 창에 언어 고르개가 있다', () {
      final source = File(
              'lib/features/collection/shell/presentation/widgets/sentence_collection_preview.dart')
          .readAsStringSync()
          .replaceAll(RegExp(r'\s+'), ' ');
      expect(source, contains("ValueKey('edit-sentence-language')"));
      final at = source.indexOf('MySentenceStore.update(');
      expect(at, greaterThan(0));
      final call = source.substring(at, source.indexOf(');', at));
      expect(call, contains('language: next.language'),
          reason: '저장이 고른 언어를 보내지 않는다');
    });
  });

  test('공유 중인 문장 id를 읽는다(기기 저장 계정은 없음)', () async {
    // 공개는 로그인해야 하므로 게스트는 늘 비어 있다.
    expect(await MySentenceStore.publishedIds('guest'), isEmpty);
  });
}
