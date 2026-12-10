// 서버 문장·단어 문서의 언어 칸(정리 잡 반복 161).
//
// 문장: 둘러보기가 이 칸으로 언어를 거르고(다른 파일), 같은 문장을 두 번 넣지
// 않는 검사도 이 칸으로 같은 언어만 본다. 어긋나면 둘러보기가 언어마다 빈다.
// 단어: **규칙이 이 칸을 요구한다**(`validWord`). 어긋나면 저장이 막힌다.
//
// 기기 쪽 JSON(내 문장·단어를 기기에 둘 때)에도 같은 글자가 많아서, 가드는
// **서버 저장소 셋만** 본다.
import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/my_word_store.dart';
import 'package:parrokit/core/content/sentence_cloud_store.dart';
import 'package:parrokit/core/content/shared_sentence_repository.dart';
import 'package:parrokit/core/content/word_cloud_store.dart';

void main() {
  String code(String path) => File(path)
      .readAsLinesSync()
      .where((line) => !line.trimLeft().startsWith('//'))
      .join('\n');

  test('값은 서버에 쌓인 글자 그대로다', () {
    expect(SentenceCloudStore.languageField, 'language');
    expect(FirestoreWordCloud.languageField, 'language');
  });

  test('둘러보기는 고른 언어의 공개 문장만 보여 준다', () async {
    final firestore = FakeFirebaseFirestore();
    // 서버에 쌓인 꼴 그대로(글자로).
    for (final (id, lang) in [('en1', 'en'), ('ko1', 'ko')]) {
      await firestore.collection(SentenceCloudStore.collection).doc(id).set({
        'ownerId': 'a',
        'authorId': 'a',
        'visibility': SentenceCloudStore.public,
        'language': lang,
        'text': 'text-$id',
        'likeCount': 0,
      });
    }
    final shared = FirestoreSharedSentenceRepository(firestore: firestore);

    final ko = await shared.list(language: 'ko', viewerId: 'v');
    expect(ko.map((s) => s.id), ['ko1']);
    expect(ko.single.language, 'ko');
  });

  test('같은 문장은 같은 언어에서만 겹친다', () async {
    final firestore = FakeFirebaseFirestore();
    final mine = SentenceCloudStore(firestore: firestore);

    expect(await mine.add('me', language: 'en', text: 'Hello.'), isTrue);
    expect(await mine.add('me', language: 'en', text: 'Hello.'), isFalse);
    expect(await mine.add('me', language: 'fr', text: 'Hello.'), isTrue);

    final docs =
        (await firestore.collection(SentenceCloudStore.collection).get()).docs;
    expect(docs.map((d) => d.data()['language']).toSet(), {'en', 'fr'});
  });

  test('단어도 같은 언어에서만 겹치고, 규칙이 보는 글자로 쓴다', () async {
    final firestore = FakeFirebaseFirestore();
    final words = FirestoreWordCloud(firestore: firestore);

    MyWord w(String lang) => MyWord(id: 'x', language: lang, word: 'nuance');
    expect(await words.add('me', w('en')), isTrue);
    expect(await words.add('me', w('en')), isFalse);
    expect(await words.add('me', w('fr')), isTrue);

    final docs =
        (await firestore.collection(FirestoreWordCloud.collection).get()).docs;
    expect(docs.map((d) => d.data()['language']).toSet(), {'en', 'fr'});
    expect((await words.load('me')).map((w) => w.language).toSet(), {'en', 'fr'});
  });

  test('단어의 언어를 바꾸면 다시 읽을 때 바뀐 언어다', () async {
    final firestore = FakeFirebaseFirestore();
    final words = FirestoreWordCloud(firestore: firestore);
    await words.add('me', MyWord(id: 'x', language: 'en', word: 'nuance'));
    final id = (await firestore.collection(FirestoreWordCloud.collection).get())
        .docs
        .single
        .id;

    await words.setLanguage(id, 'fr');

    expect((await words.load('me')).single.language, 'fr');
  });

  test('규칙이 단어의 그 칸을 요구한다', () {
    final rules = File('firestore.rules').readAsStringSync();
    expect(rules, contains('d.${FirestoreWordCloud.languageField} is string'));
  });

  group('서버 저장소 셋에 손으로 적은 이름이 없다', () {
    const declarations = {
      'lib/core/content/sentence_cloud_store.dart',
      'lib/core/content/word_cloud_store.dart',
    };

    test('선언 말고는 없다', () {
      for (final path in [
        ...declarations,
        'lib/core/content/shared_sentence_repository.dart',
      ]) {
        final n = "'language'".allMatches(code(path)).length;
        expect(n, declarations.contains(path) ? 1 : 0, reason: path);
      }
    });
  });
}
