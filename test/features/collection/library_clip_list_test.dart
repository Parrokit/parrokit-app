// 보관함의 클립 목록: 열기, 밀어서 지우기·편집, 클립 메뉴(정리 잡 반복 376).
//
// 반복 375가 그룹·폴더 단계를 묶었다. 여기는 그 아래 **클립 단계**다
// (`clip_list_view` 223줄, 폴더 화면의 클립 메뉴). 클립 하나를 지우는 가장
// 가까운 길이라, 틀리면 되돌릴 수 없다:
// - 취소했는데 지워진다 / 옆 클립이 지워진다
// - 다른 클립이 재생된다
//
// 가짜 없이 진짜 `ClipProvider`와 메모리 DB로 돌린다.
//
// 실행: flutter test test/features/collection/library_clip_list_test.dart
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:parrokit/core/app/router/app_routes.dart';
import 'package:parrokit/core/domain/collection_clip/domain/repositories/clip_migration_repository.dart';
import 'package:parrokit/core/infrastructure/services/cloud/google_drive_storage_service.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/shared/utils/show_toast.dart';
import 'package:parrokit/core/shared/widgets/expandable_action_fab.dart';
import 'package:parrokit/core/state/provider/clip_provider.dart';
import 'package:parrokit/data/local/app_database.dart';
import 'package:parrokit/features/collection/library/presentation/providers/tag_filter_provider.dart';
import 'package:parrokit/features/collection/library/presentation/sections/library_folder_section.dart';
import 'package:parrokit/features/collection/library/presentation/widgets/folder_card.dart';
import 'package:parrokit/features/collection/library/presentation/widgets/swipe_action_tile.dart';

class _Drive extends GoogleDriveStorageService {}

/// 용량 재기만 받는다(뒤에서 돌고 실패해도 삼킨다).
class _Migration implements ClipMigrationRepository {
  @override
  dynamic noSuchMethod(Invocation i) =>
      throw UnsupportedError('${i.memberName}');
}

void main() {
  late AppDatabase db;
  late ClipProvider provider;
  late TagFilterProvider tags;
  late GoRouter router;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    provider = ClipProvider(db,
        currentUid: () => null,
        googleDriveStorageService: _Drive(),
        clipMigrationRepository: _Migration());
    tags = TagFilterProvider(db);
  });

  tearDown(() async {
    await pumpEventQueue();
    tags.dispose();
    provider.dispose();
    await db.close();
  });

  Future<int> addClip(int folderId, String title, {int durationMs = 6000}) =>
      db.into(db.clips).insert(ClipsCompanion.insert(
          title: title,
          filePath: '/none/$title.mp4',
          durationMs: durationMs,
          collectionId: Value(folderId)));

  Future<List<String>> clipTitles() async =>
      [for (final c in await db.select(db.clips).get()) c.title]..sort();

  Future<T> io<T>(WidgetTester tester, Future<T> Function() body) async =>
      (await tester.runAsync(body)) as T;

  /// 화면이 시킨 DB 일이 끝나도록 넘긴다.
  Future<void> settle(WidgetTester tester, {int rounds = 10}) async {
    for (var i = 0; i < rounds; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump(const Duration(milliseconds: 60));
    }
    await tester.pump(const Duration(seconds: 1));
  }

  /// '영어' 그룹에 '미드'(클립 둘)·'빈 폴더'를 깔고 화면을 띄운다.
  late int firstClipId;
  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(440, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await io(tester, () async {
      final english =
          await db.into(db.groups).insert(GroupsCompanion.insert(name: '영어'));
      Future<int> folder(String name) async {
        final id = await db
            .into(db.collections)
            .insert(CollectionsCompanion.insert(name: name));
        await db.into(db.groupCollections).insert(
            GroupCollectionsCompanion.insert(
                groupId: english, collectionId: id));
        return id;
      }

      final drama = await folder('미드 & 영드');
      await folder('빈 폴더');
      firstClipId = await addClip(drama, '프렌즈');
      await addClip(drama, '오피스');
      await provider.loadGroups();
    });

    GoRoute stub(String path, String Function(GoRouterState) label) => GoRoute(
        path: path,
        builder: (context, state) => Scaffold(body: Text(label(state))));
    String q(GoRouterState s, String key) => s.uri.queryParameters[key] ?? '-';

    router = GoRouter(routes: [
      GoRoute(
          path: '/',
          builder: (context, state) =>
              const Scaffold(body: LibraryFolderSection())),
      stub('${AppRoutes.clipsPath}/${AppRoutes.clipsPlayPath}',
          (s) => '재생 ${q(s, AppRoutes.clipIdQuery)}'),
      stub('${AppRoutes.clipsPath}/${AppRoutes.clipsCreatePath}',
          (s) => '만들기 ${q(s, AppRoutes.collectionNameQuery)}'),
      stub(
          '${AppRoutes.clipsPath}/${AppRoutes.clipsEditPath}',
          (s) => '편집 ${q(s, AppRoutes.clipIdQuery)} '
              '${q(s, AppRoutes.collectionNameQuery)}'),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<ClipProvider>.value(value: provider),
        ChangeNotifierProvider<TagFilterProvider>.value(value: tags),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light,
        scaffoldMessengerKey: scaffoldMessengerKey,
        routerConfig: router,
      ),
    ));
    await settle(tester, rounds: 4);
  }

  Finder card(String name) => find.widgetWithText(FolderCard, name);

  Future<void> enter(WidgetTester tester, String cardName) async {
    await tester.tap(card(cardName));
    await settle(tester, rounds: 6);
  }

  /// 그룹 → 폴더로 들어가 클립 목록을 띄운다.
  Future<void> openClips(WidgetTester tester,
      {String folder = '미드 & 영드'}) async {
    await open(tester);
    await enter(tester, '영어');
    await enter(tester, folder);
  }

  /// 그 클립 줄을 왼쪽으로 밀어 동작 칸을 연다.
  Future<void> swipe(WidgetTester tester, String title) async {
    await tester.drag(find.text(title), const Offset(-240, 0));
    await tester.pumpAndSettle();
  }

  /// 그 클립 줄의 동작 칸에 있는 단추(줄마다 같은 이름의 단추가 있다).
  Finder action(String title, String label) => find.descendant(
      of: find.ancestor(
          of: find.text(title), matching: find.byType(SwipeActionTile)),
      matching: find.text(label));

  Future<void> menu(WidgetTester tester, String line) async {
    await tester.tap(find.byType(ExpandableActionFab));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, line));
    await tester.pumpAndSettle();
  }

  group('보기', () {
    testWidgets('폴더에 들어가면 그 폴더의 클립이 길이·저장 상태와 함께 보인다', (tester) async {
      await openClips(tester);

      expect(find.text('프렌즈'), findsOneWidget);
      expect(find.text('오피스'), findsOneWidget);
      expect(find.byType(SwipeActionTile), findsNWidgets(2));
      // 이 기기에만 있는 클립이다.
      expect(find.text('이 기기에만'), findsNWidgets(2));
      // 어디인지: 보관함 > 그룹 > 폴더.
      expect(find.text('미디어 보관함'), findsOneWidget);
      expect(find.text('영어'), findsOneWidget);
      expect(find.text('미드 & 영드'), findsOneWidget);
    });

    testWidgets('클립이 없는 폴더는 그렇게 알린다', (tester) async {
      await openClips(tester, folder: '빈 폴더');

      expect(find.text('아직 클립이 없어요'), findsOneWidget);
      expect(find.byType(SwipeActionTile), findsNothing);
    });

    testWidgets('클립을 누르면 그 클립의 재생 화면으로 간다', (tester) async {
      await openClips(tester);
      await tester.tap(find.text('프렌즈'));
      await tester.pumpAndSettle();

      expect(find.text('재생 $firstClipId'), findsOneWidget);
    });
  });

  group('밀어서 지우기', () {
    testWidgets('어느 클립인지 보여 주며 묻기만 하고 아직 지우지 않는다', (tester) async {
      await openClips(tester);
      await swipe(tester, '오피스');
      await tester.tap(action('오피스', '지우기'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AlertDialog, '지울까요?'), findsOneWidget);
      expect(
          find.descendant(
              of: find.byType(AlertDialog), matching: find.text('오피스')),
          findsOneWidget);
      expect(await io(tester, clipTitles), ['오피스', '프렌즈']);
    });

    testWidgets('취소하면 지우지 않는다', (tester) async {
      await openClips(tester);
      await swipe(tester, '오피스');
      await tester.tap(action('오피스', '지우기'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, '취소'));
      await settle(tester, rounds: 4);

      expect(await io(tester, clipTitles), ['오피스', '프렌즈']);
      expect(find.text('지웠어요.'), findsNothing);
    });

    testWidgets('지우면 민 그 클립만 DB에서 사라지고 알린다', (tester) async {
      await openClips(tester);
      await swipe(tester, '오피스');
      await tester.tap(action('오피스', '지우기'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, '지우기'));
      await settle(tester);

      expect(await io(tester, clipTitles), ['프렌즈']);
      expect(find.text('지웠어요.'), findsOneWidget);
      expect(find.text('프렌즈'), findsOneWidget);
    });
  });

  // 다른 일(옮기기·지우기)이 도는 중이면 지우지 않는다. 그때 지웠다고 하면 거짓이다.
  testWidgets('지우지 못했으면 지웠다고 하지 않고 그렇게 알린다', (tester) async {
    await openClips(tester);
    await swipe(tester, '오피스');
    await tester.tap(action('오피스', '지우기'));
    await tester.pumpAndSettle();
    provider.startStorageTransfer(1, '옮기는 중이에요');
    await tester.tap(find.widgetWithText(FilledButton, '지우기'));
    await settle(tester, rounds: 4);

    expect(find.text('지우지 못했어요. 다시 해 주세요.'), findsOneWidget);
    expect(find.text('지웠어요.'), findsNothing);
    expect(await io(tester, clipTitles), ['오피스', '프렌즈']);

    provider.endStorageTransfer();
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('밀어서 편집을 누르면 그 클립과 지금 폴더 이름을 실어 편집 화면으로 간다', (tester) async {
    await openClips(tester);
    await swipe(tester, '프렌즈');
    await tester.tap(action('프렌즈', '편집'));
    await tester.pumpAndSettle();

    // 폴더 이름의 '&'와 빈칸이 주소에서 깨지지 않는다.
    expect(find.text('편집 $firstClipId 미드 & 영드'), findsOneWidget);
  });

  group('클립 메뉴', () {
    testWidgets('클립 추가는 지금 폴더 이름을 실어 만들기 화면으로 간다', (tester) async {
      await openClips(tester);
      expect(
          tester
              .widget<ExpandableActionFab>(find.byType(ExpandableActionFab))
              .label,
          '클립 메뉴');
      await menu(tester, '클립 추가');

      expect(find.text('만들기 미드 & 영드'), findsOneWidget);
    });

    // 어느 폴더에 넣을지 정해지지 않은 자리다.
    testWidgets("'그룹 내 모든 클립'에서는 클립 추가가 없다", (tester) async {
      await openClips(tester, folder: '그룹 내 모든 클립');
      expect(find.text('프렌즈'), findsOneWidget);

      await tester.tap(find.byType(ExpandableActionFab));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ListTile, '클립 추가'), findsNothing);
      expect(find.widgetWithText(ListTile, '선택 모드'), findsOneWidget);
    });

    testWidgets('선택 모드로 바꾸면 줄마다 고르는 칸이 생기고, 누르면 고른다', (tester) async {
      await openClips(tester);
      await menu(tester, '선택 모드');
      await settle(tester, rounds: 2);

      expect(find.byType(Checkbox), findsNWidgets(2));
      // 고르는 동안에는 메뉴 단추와 밀어서 여는 칸이 없다.
      expect(find.byType(ExpandableActionFab), findsNothing);
      expect(find.byType(SwipeActionTile), findsNothing);

      await tester.tap(find.text('프렌즈'));
      await tester.pump();
      expect(provider.selectedClipIds, {firstClipId});

      // 누른다고 재생하러 가지 않는다.
      expect(find.text('재생 $firstClipId'), findsNothing);
      await tester.tap(find.text('프렌즈'));
      await tester.pump();
      expect(provider.selectedClipIds, isEmpty);
    });
  });

  group('빵부스러기', () {
    testWidgets('가운데 칸을 누르면 폴더 목록으로 돌아간다', (tester) async {
      await openClips(tester);
      await tester.tap(find.text('영어'));
      await settle(tester, rounds: 6);

      expect(card('미드 & 영드'), findsOneWidget);
      expect(card('빈 폴더'), findsOneWidget);
      expect(find.text('프렌즈'), findsNothing);
    });

    testWidgets('첫 칸을 누르면 맨 위(그룹 목록)로 돌아간다', (tester) async {
      await openClips(tester);
      await tester.tap(find.text('미디어 보관함'));
      await settle(tester, rounds: 6);

      expect(card('영어'), findsOneWidget);
      expect(card('모든 폴더'), findsOneWidget);
      expect(card('미드 & 영드'), findsNothing);
    });
  });
}
