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

  // 남이 올린 문장은 '내 문장'이 아니다(정리 잡 반복 804, `&&`·`||` 바꾸기).
  // `isMine`은 로그인했고 글쓴이가 나일 때만 참이다. 로그인한 채로 남의 문장을
  // 저장·빼기 해 보는 테스트가 없어서 `&&`를 `||`로 바꿔도 통과했다 - 그러면
  // 로그인한 사람에게 모든 공개 문장이 '내가 올린 문장'이 되어, 저장해도 가져간
  // 수가 안 오르고 빼려 해도 '내 문장에서 지워 주세요'만 뜨며 빠지지 않는다.
  testWidgets('남의 문장은 저장하면 가져간 수가 오르고, 다시 누르면 빠진다', (tester) async {
    await seedSentence(
      firestore,
      'mina-seed',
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

    final save = find.byTooltip('내 문장에 저장').first;
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(await MySentenceStore.load('me'), hasLength(1));
    final list = await repo.list(language: '영어', viewerId: 'me');
    expect(list.single.importCount, 1, reason: '남의 문장을 가져갔다');

    await tester.tap(find.byTooltip('내 문장에서 빼기').first);
    await tester.pumpAndSettle();
    expect(await MySentenceStore.load('me'), isEmpty);
  });

  // 로그인한 사람이 전에 누른 좋아요는 열 때 하트로 보인다(정리 잡 반복 819,
  // `==`·`!=` 바꾸기). 읽을 때 보는 사람을 넘기는 `requestedAccount == 'guest'
  // ? '' : requestedAccount`를 뒤집어도 통과했다 - 열 때 이미 눌린 좋아요를
  // 보는 테스트가 없었다. 뒤집히면 로그인한 사람의 좋아요가 안 읽혀 하트가
  // 비어 보이고, 다시 누르면 좋아요를 한 번 더 보낸다.
  testWidgets('전에 누른 좋아요는 열 때 하트로 보인다', (tester) async {
    await seedSentence(
      firestore,
      'liked-seed',
      ownerId: 'mina',
      authorName: 'Mina',
      text: 'Could I get this to go?',
      translation: '이거 포장해 주실 수 있나요?',
      topic: '카페',
      visibility: 'public',
    );
    await firestore
        .collection('users')
        .doc('me')
        .collection('sentence_likes')
        .doc('liked-seed')
        .set({'at': DateTime(2026, 12, 1)});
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
    expect(find.byIcon(Icons.favorite_rounded), findsOneWidget);
  });

  // 저장하면 그 문장 카드의 '가져간 사람 수'만 하나 오른다(정리 잡 반복 820,
  // `==`·`!=` 바꾸기). 서버 수는 위 테스트가 보지만 카드 숫자를 바꾸는
  // `item.id == sentence.id`를 뒤집어도 통과했다 - 그러면 저장한 문장은 그대로고
  // 옆의 다른 문장 수가 오른다.
  testWidgets('저장하면 그 문장 카드의 가져간 수만 하나 오른다', (tester) async {
    for (final (id, text) in [
      ('a-seed', 'Could I get this to go?'),
      ('b-seed', 'Is this seat taken?'),
    ]) {
      await seedSentence(firestore, id,
          ownerId: 'mina',
          authorName: 'Mina',
          text: text,
          translation: '뜻',
          topic: '카페',
          visibility: 'public');
    }
    await tester.pumpWidget(ChangeNotifierProvider<UserProvider>.value(
      value: _User(),
      child: MaterialApp(
        home: Scaffold(
          body: SentenceCollectionPreview(repository: repo, exploreOnly: true),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    final card = find.text('Could I get this to go?');
    await tester.scrollUntilVisible(card, 300,
        scrollable: find.byType(Scrollable).first);

    Finder cardOf(String text) => find
        .ancestor(
            of: find.text(text),
            matching: find.byWidgetPredicate((w) =>
                w.key == const ValueKey('sentence-card-saved') ||
                w.key == const ValueKey('sentence-card-unsaved')))
        .first;
    String importsOf(String text) => tester
        .widget<Text>(find.descendant(
            of: cardOf(text),
            matching: find.byKey(const ValueKey('shared-import-count'))))
        .data!;

    expect(importsOf('Could I get this to go?'), '0');
    expect(importsOf('Is this seat taken?'), '0');
    final save = find.descendant(
        of: cardOf('Could I get this to go?'),
        matching: find.byTooltip('내 문장에 저장'));
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(importsOf('Could I get this to go?'), '1');
    expect(importsOf('Is this seat taken?'), '0');
  });

  // 주제 칩을 고르면 그 주제 문장만 보인다(정리 잡 반복 821, `==`·`!=` 바꾸기).
  // 둘러보기에서 주제를 골라 보는 테스트가 없어서 `item.topic == category`를
  // `!=`로 바꿔도 통과했다 - 그러면 '카페'를 고르면 카페만 빠지고 나머지가 보인다.
  testWidgets("주제 칩 '카페'를 고르면 카페 문장만 보인다", (tester) async {
    for (final (id, text, topic) in [
      ('cafe-seed', 'Could I get this to go?', '카페'),
      ('trip-seed', 'Where is the station?', '여행'),
    ]) {
      await seedSentence(firestore, id,
          ownerId: 'mina',
          authorName: 'Mina',
          text: text,
          translation: '뜻',
          topic: topic,
          visibility: 'public');
    }
    await tester.pumpWidget(ChangeNotifierProvider<UserProvider>.value(
      value: _User(),
      child: MaterialApp(
        home: Scaffold(
          body: SentenceCollectionPreview(repository: repo, exploreOnly: true),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Could I get this to go?', skipOffstage: false),
        findsOneWidget);
    expect(find.text('Where is the station?', skipOffstage: false),
        findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, '카페'));
    await tester.pumpAndSettle();
    expect(find.text('Could I get this to go?', skipOffstage: false),
        findsOneWidget);
    expect(
        find.text('Where is the station?', skipOffstage: false), findsNothing);
  });
}
