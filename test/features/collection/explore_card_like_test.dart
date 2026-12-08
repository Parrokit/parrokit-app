// 둘러보기 카드의 좋아요 단추(정리 잡 반복 768, 부정 빼기).
// 누르면 지금과 반대로 바꾼다(`setSharedLiked(sentence, !sentence.liked)`).
// 이 부정이 빠지면 눌러도 늘 '좋아요 안 함'으로만 보내, 하트가 켜지지 않는다.
// 상세 창의 좋아요는 따로 테스트가 있지만 카드 단추를 누르는 테스트는 없었다.
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/my_sentence_store.dart';
import 'package:parrokit/core/content/shared_sentence_repository.dart';
import 'package:parrokit/core/state/provider/user_provider.dart';
import 'package:parrokit/data/models/user.dart';
import 'package:parrokit/features/collection/shell/presentation/widgets/sentence_collection_preview.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/sentence_seed.dart';

class _User extends ChangeNotifier implements UserProvider {
  @override
  AppUser? get currentUser => const AppUser(id: 'me', displayName: '앵무');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late FakeFirebaseFirestore firestore;
  late FirestoreSharedSentenceRepository repo;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    MySentenceStore.cloud = null;
    firestore = FakeFirebaseFirestore();
    repo = FirestoreSharedSentenceRepository(firestore: firestore);
  });

  testWidgets('카드의 하트를 누르면 켜지고, 다시 누르면 꺼진다', (tester) async {
    await seedSentence(
      firestore,
      'my-seed',
      ownerId: 'mina',
      authorName: 'Mina',
      text: 'Could I get this to go?',
      translation: '이거 포장해 주실 수 있나요?',
      topic: '카페',
      visibility: 'public',
    );
    await tester.pumpWidget(ChangeNotifierProvider<UserProvider>.value(
      value: _User(),
      child: MaterialApp(
        home: Scaffold(
          body: SentenceCollectionPreview(repository: repo, exploreOnly: true),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Could I get this to go?'), 300,
        scrollable: find.byType(Scrollable).first);
    final like = find.byTooltip('좋아요').first;
    await tester.ensureVisible(like);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite_rounded), findsNothing);

    await tester.tap(like);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
    final list = await repo.list(language: '영어', viewerId: 'me');
    expect(list.single.liked, isTrue, reason: '서버에도 좋아요가 남는다');

    await tester.tap(find.byTooltip('좋아요').first);
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite_rounded), findsNothing);
  });
}
