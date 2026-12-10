import 'package:cloud_firestore/cloud_firestore.dart';

import 'default_conversation_sentences.dart';
import 'package:parrokit/core/content/cloud_owner_field.dart';

/// 로그인한 사용자의 "내 문장"을 Firestore `sentences` 컬렉션에 보관한다.
///
/// 내 문장과 둘러보기에 공개된 문장은 같은 문서이고 `visibility`로만 구분한다.
/// - `ownerId`: 문서를 가진 사람. 읽기·수정·삭제 권한의 기준이다.
/// - `authorId`, `authorName`: 원작자. 내가 만든 문장이면 나, 남의 문장을 저장한 사본이면 원작자.
/// - `sourceSharedId`: 남의 공개 문장을 저장한 사본이면 원본 문서 id.
/// - `visibility`: `private`이면 나만, `public`이면 둘러보기에 보인다.
///   `public`은 `ownerId == authorId`일 때만 가능하다(보안 규칙이 강제한다).
class SentenceCloudStore {
  SentenceCloudStore({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  static const collection = 'sentences';
  static const private = 'private';
  static const public = 'public';

  /// 공개 여부 칸(정리 잡 반복 157). 값은 [private]·[public].
  ///
  /// **보안 규칙이 이 이름과 값으로** 누가 읽을지를 가른다
  /// (`resource.data.visibility == 'public'`이면 로그인한 누구나). 둘러보기
  /// 목록도 이 칸으로 걸러야 규칙이 연다. 이름이 어긋나면 공개한 문장이
  /// 둘러보기에 안 나오고(공개하기가 엉뚱한 칸만 고친다), 목록 조회는
  /// 규칙에 막힌다.
  static const visibilityField = 'visibility';

  /// 원작자 칸(정리 잡 반복 159). 남의 공개 문장을 저장한 **사본**은 원작자가
  /// 주인([ownerIdField])과 다르다.
  ///
  /// **규칙이 이 이름으로 가른다** - 공개로 바꾸려면 내가 원작자여야 하고,
  /// 원작자는 바꿀 수 없다. 앱은 이 칸으로 **차단한 사람의 문장을 빼고**, 내
  /// 문장을 내가 가져가면 세지 않는다.
  ///
  /// 글·댓글에도 같은 이름의 칸이 있지만(`authorIdField`, `post.dart`) **다른
  /// 문서**라 묶지 않는다.
  static const authorIdField = 'authorId';

  /// 언어 칸(정리 잡 반복 161). 둘러보기는 이 칸으로 언어를 거르고, 같은
  /// 문장을 두 번 넣지 않는 검사도 이 칸으로 같은 언어만 본다. 쓰는 곳은 이
  /// 파일이고 둘러보기(`shared_sentence_repository.dart`)는 다른 파일이다 -
  /// 어긋나면 둘러보기가 언어마다 텅 빈다.
  static const languageField = 'language';

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _sentences =>
      _firestore.collection(collection);

  /// 내 문장을 오래된 순으로 돌려준다.
  Future<List<DefaultConversationSentence>> load(String ownerId) async {
    final snapshot =
        await _sentences.where(ownerIdField, isEqualTo: ownerId).get();
    return [
      for (final doc in snapshot.docs) _fromDoc(doc.id, doc.data()),
    ]..sort((a, b) => a.addedAt!.compareTo(b.addedAt!));
  }

  /// 같은 언어에 같은 문장이 이미 있으면 추가하지 않고 false를 돌려준다.
  Future<bool> add(
    String ownerId, {
    required String language,
    required String text,
    String translation = '',
    String pronunciation = '',
    String topic = '내 문장',
    String author = '',
    String authorId = '',
    String sourceSharedId = '',
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return false;
    final sameLanguage = await _sentences
        .where(ownerIdField, isEqualTo: ownerId)
        .where(languageField, isEqualTo: language)
        .get();
    final duplicated = sameLanguage.docs
        .any((doc) => (doc.data()['text'] as String? ?? '').trim() == trimmed);
    if (duplicated) return false;
    // 앱이 문장 id를 "my-"로 시작하는 것으로 내 문장임을 알아본다.
    final id = 'my-${_sentences.doc().id}';
    await _sentences.doc(id).set({
      ownerIdField: ownerId,
      authorIdField: authorId.isNotEmpty ? authorId : ownerId,
      'authorName': author.trim(),
      languageField: language,
      'text': trimmed,
      'translation': translation.trim(),
      'pronunciation': pronunciation.trim(),
      'topic': topic,
      visibilityField: private,
      'likeCount': 0,
      'createdAt': FieldValue.serverTimestamp(),
      if (sourceSharedId.isNotEmpty) 'sourceSharedId': sourceSharedId,
    });
    return true;
  }

  /// 문장·발음·뜻을 고친다. 공개 여부와 좋아요 수는 건드리지 않는다.
  Future<void> update(
    String id, {
    required String text,
    required String language,
    required String pronunciation,
    required String translation,
  }) =>
      _sentences.doc(id).update({
        'text': text.trim(),
        // 언어도 고친다(6차 반복 71). 공개한 문장이면 둘러보기에서도 그
        // 언어로 옮겨 간다 - 잘못 들어간 것을 바로잡는 것이 맞다.
        languageField: language,
        'pronunciation': pronunciation.trim(),
        'translation': translation.trim(),
      });

  /// 지금 둘러보기에 공개 중인 내 문장 id들.
  Future<Set<String>> publishedIds(String ownerId) async {
    final snapshot = await _sentences
        .where(ownerIdField, isEqualTo: ownerId)
        .where(visibilityField, isEqualTo: public)
        .get();
    return {for (final doc in snapshot.docs) doc.id};
  }

  Future<void> remove(String id) => _sentences.doc(id).delete();

  DefaultConversationSentence _fromDoc(String id, Map<String, dynamic> data) =>
      DefaultConversationSentence(
        id: id,
        language: data[languageField] as String? ?? '',
        text: data['text'] as String? ?? '',
        translation: data['translation'] as String? ?? '',
        pronunciation: data['pronunciation'] as String? ?? '',
        topic: data['topic'] as String? ?? '내 문장',
        author: data['authorName'] as String? ?? '',
        authorId: data[authorIdField] as String? ?? '',
        sourceSharedId: data['sourceSharedId'] as String? ?? '',
        // 방금 만들어 서버 시각이 아직 없으면 지금으로 본다.
        addedAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );
}
