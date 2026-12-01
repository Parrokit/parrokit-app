// 공감·스크랩의 하위 컬렉션 이름을 **쓰는 쪽·읽는 쪽·규칙**이 같게 쓴다
// (정리 잡 반복 138).
//
// 어긋나면 조용하다.
// - 쓰는 쪽과 읽는 쪽이 다르면 **활동 목록이 빈다** — 누를 때는 멀쩡히 되고
//   목록만 비어서, 쓰기가 안 된 것처럼 보인다
// - 규칙과 다르면 **permission-denied**로 눌리지도 않는다
//
// 실행: flutter test test/features/community/activity_collection_parity_test.dart
import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/community/shell/data/community_collections.dart';
import 'package:parrokit/features/community/shell/data/repositories/community_repository.dart';

void main() {
  // 쓴 자리에서 그대로 읽히는지 **실제로** 해 본다. 이름이 어긋나면 여기서
  // 먼저 깨진다(가짜 Firestore라 규칙은 보지 않는다).
  group('쓴 것을 읽는다', () {
    late FakeFirebaseFirestore firestore;
    late CommunityRepository repository;

    setUp(() {
      firestore = FakeFirebaseFirestore();
      repository = CommunityRepository(firestore: firestore);
    });

    Future<void> seedPost() =>
        firestore.collection('posts').doc('p1').set({'likeCount': 0, 'scrapCount': 0});

    test('공감을 누르면 활동 목록이 읽는 자리에 담긴다', () async {
      await seedPost();
      await repository.toggleLike('p1', 'u1', true);

      final written = await firestore
          .collection('users')
          .doc('u1')
          .collection(likesCollection)
          .get();
      expect(written.docs.map((d) => d.id), ['p1']);
    });

    test('스크랩도 같은 자리에 담긴다', () async {
      await seedPost();
      await repository.toggleScrap('p1', 'u1', true);

      final written = await firestore
          .collection('users')
          .doc('u1')
          .collection(scrapsCollection)
          .get();
      expect(written.docs.map((d) => d.id), ['p1']);
    });
  });

  // 규칙이 그 이름으로 길을 열어 둔다. 앱이 다른 이름을 쓰면 눌리지 않는다.
  test('규칙이 같은 이름으로 길을 열어 둔다', () {
    final rules = File('firestore.rules').readAsStringSync();
    expect(rules, contains('match /$likesCollection/{postId}'));
    expect(rules, contains('match /$scrapsCollection/{postId}'));
  });

  group('손으로 적어 둔 곳이 없다', () {
    String code(String path) => File(path)
        .readAsLinesSync()
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');

    // 자리를 이름으로 적지 않고 **범위로** 본다(반복 101). 커뮤니티 전체와
    // 활동 쪽을 훑는다.
    test('커뮤니티 어디에도 그 이름을 손으로 적지 않는다', () {
      final offenders = <String>[];
      for (final entity in Directory('lib/features/community')
          .listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        // 이름을 **담은** 자리는 뺀다.
        if (entity.path ==
            'lib/features/community/shell/data/community_collections.dart') {
          continue;
        }
        final source = code(entity.path);
        for (final name in ['likes', 'scraps']) {
          if (source.contains("collection('$name')")) {
            offenders.add('${entity.path}: $name');
          }
        }
      }
      expect(offenders, isEmpty);
    });

    test('쓰는 쪽과 읽는 쪽이 공용 이름을 쓴다', () {
      final writer = code(
          'lib/features/community/shell/data/repositories/community_repository_user_action.dart');
      expect(writer, contains('collection(likesCollection)'));
      expect(writer, contains('collection(scrapsCollection)'));

      final reader = code(
          'lib/features/community/activity/data/repositories/activity_repository_impl.dart');
      expect(reader, contains('collection(likesCollection)'));
      expect(reader, contains('collection(scrapsCollection)'));
    });

    // 담은 곳이 하나여야 한다. 둘이 되면 또 갈라진다.
    test('이름을 담은 곳이 하나다', () {
      final owners = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) =>
              code(file.path).contains("const String likesCollection ="))
          .map((file) => file.path)
          .toList();
      expect(owners, [
        'lib/features/community/shell/data/community_collections.dart',
      ]);
    });
  });
}
