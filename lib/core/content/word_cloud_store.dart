import 'package:cloud_firestore/cloud_firestore.dart';

import 'my_word_store.dart';
import 'package:parrokit/core/content/cloud_owner_field.dart';

/// 로그인한 사용자의 단어를 Firestore `words`에 둔다. 본인만 읽고 쓴다
/// (firestore.rules의 match /words). 규칙이 배포되기 전에는 저장이
/// permission-denied로 실패하고, MyWordStore가 이 기기에 남긴다.
class FirestoreWordCloud implements WordCloud {
  FirestoreWordCloud({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  static const collection = 'words';

  /// 언어 칸(정리 잡 반복 161). **규칙이 이 칸을 요구한다**(`validWord`:
  /// `d.language is string`) - 이름이 어긋나면 단어 저장이 규칙에 막힌다.
  /// 같은 단어를 두 번 넣지 않는 검사도 이 칸으로 같은 언어만 본다.
  static const languageField = 'language';

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _words =>
      _firestore.collection(collection);

  @override
  Future<List<MyWord>> load(String ownerId) async {
    final snapshot = await _words.where(ownerIdField, isEqualTo: ownerId).get();
    return [
      for (final doc in snapshot.docs)
        MyWord(
          id: doc.id,
          language: doc.data()[languageField] as String? ?? '',
          word: doc.data()['word'] as String? ?? '',
          meaning: doc.data()['meaning'] as String? ?? '',
          // 발음을 읽지 않아서, 로그인 계정에서는 적어 둔 발음이 다시 열면
          // 늘 비어 보였다(6차 반복 70). 쓰는 쪽(add)에도 빠져 있었다.
          pronunciation: doc.data()['pronunciation'] as String? ?? '',
          // 예전 문서는 예문이 하나였다(example·exampleTranslation).
          examples: parseWordExamples(
            doc.data()['examples'],
            legacyText: doc.data()['example'] as String? ?? '',
            legacyTranslation:
                doc.data()['exampleTranslation'] as String? ?? '',
            legacySentenceId: doc.data()['sourceSentenceId'] as String? ?? '',
          ),
          // 유의어는 나중에 생긴 칸이라, 예전 문서에는 없다(5차).
          synonyms: parseWordSynonyms(doc.data()['synonyms']),
          topic: doc.data()['topic'] as String? ?? '내 단어',
          addedAt: (doc.data()['createdAt'] as Timestamp?)?.toDate() ??
              DateTime.now(),
        ),
    ];
  }

  @override
  Future<bool> add(String ownerId, MyWord word,
      {bool allowDuplicate = false}) async {
    if (!allowDuplicate && await _hasSame(ownerId, word)) return false;
    await _words.doc().set({
      ownerIdField: ownerId,
      languageField: word.language,
      'word': word.word,
      'meaning': word.meaning,
      // 이 칸이 없어서 추가할 때 적은 발음이 서버에 올라가지 않았다
      // (6차 반복 70). 규칙(validWord)은 처음부터 이 칸을 받고 있었다.
      'pronunciation': word.pronunciation,
      // 첫 예문은 예전 이름으로도 쓴다(예전 앱과 서버 규칙이 이 이름을 본다).
      'example': word.example,
      'exampleTranslation': word.exampleTranslation,
      'sourceSentenceId': word.sourceSentenceId,
      'examples': [for (final e in word.examples) e.toJson()],
      'synonyms': word.synonyms,
      'topic': word.topic,
      'createdAt': FieldValue.serverTimestamp(),
    });
    return true;
  }

  Future<bool> _hasSame(String ownerId, MyWord word) async {
    final same = await _words
        .where(ownerIdField, isEqualTo: ownerId)
        .where(languageField, isEqualTo: word.language)
        .get();
    final normalized = word.word.trim().toLowerCase();
    return same.docs.any((d) =>
        (d.data()['word'] as String? ?? '').trim().toLowerCase() == normalized);
  }

  @override
  Future<void> setLanguage(String id, String language) =>
      _words.doc(id).update({languageField: language});

  @override
  Future<void> setWord(String id, String word) =>
      _words.doc(id).update({'word': word});

  @override
  Future<void> setMeaning(String id, String meaning) =>
      _words.doc(id).update({'meaning': meaning});

  @override
  Future<void> setPronunciation(String id, String pronunciation) =>
      _words.doc(id).update({'pronunciation': pronunciation});

  @override
  Future<void> setSynonyms(String id, List<String> synonyms) =>
      _words.doc(id).update({'synonyms': synonyms});

  @override
  Future<void> setExamples(String id, List<WordExample> examples) =>
      _words.doc(id).update({
        'examples': [for (final e in examples) e.toJson()],
      });

  @override
  Future<void> remove(String id) => _words.doc(id).delete();
}
