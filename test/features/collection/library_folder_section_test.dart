// 보관함의 폴더 화면에서 그룹·폴더를 더하고, 이름을 바꾸고, 지우면
// (정리 잡 반복 375).
//
// `ClipProvider` 쪽 일은 따로 묶여 있지만(`clip_provider_library_nav_test` 등)
// 이 화면(418줄)은 한 줄도 돌지 않았다. **사용자의 클립을 지우는 자리**라
// 화면이 잘못 이으면 되돌릴 수 없다:
// - 취소했는데 지워진다
// - 옆 폴더가 지워진다
// - '그룹 안의 폴더와 클립은 지워지지 않아요'라고 해 놓고 지운다
//
// 가짜 없이 진짜 `ClipProvider`와 메모리 DB로 돌려 **DB에 남은 것**을 본다.
//
// 실행: flutter test test/features/collection/library_folder_section_test.dart
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:parrokit/core/domain/collection_clip/domain/repositories/clip_migration_repository.dart';
import 'package:parrokit/core/infrastructure/services/cloud/google_drive_storage_service.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/shared/utils/show_toast.dart';
import 'package:parrokit/core/shared/widgets/expandable_action_fab.dart';
import 'package:parrokit/core/state/provider/clip_provider.dart';
import 'package:parrokit/data/local/app_database.dart';
import 'package:parrokit/features/collection/library/presentation/sections/library_folder_section.dart';
import 'package:parrokit/features/collection/library/presentation/widgets/folder_card.dart';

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

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    provider = ClipProvider(db,
        currentUid: () => null,
        googleDriveStorageService: _Drive(),
        clipMigrationRepository: _Migration());
  });

  tearDown(() async {
    await pumpEventQueue();
    provider.dispose();
    await db.close();
  });

  // ── DB에 깔아 두기·읽기(진짜 비동기라 runAsync 안에서 한다) ─────────────
  Future<int> addGroup(String name) =>
      db.into(db.groups).insert(GroupsCompanion.insert(name: name));

  Future<int> addFolder(String name, {int? inGroup}) async {
    final id = await db
        .into(db.collections)
        .insert(CollectionsCompanion.insert(name: name));
    if (inGroup != null) {
      await db.into(db.groupCollections).insert(
          GroupCollectionsCompanion.insert(groupId: inGroup, collectionId: id));
    }
    return id;
  }

  Future<int> addClip(int folderId, String title) =>
      db.into(db.clips).insert(ClipsCompanion.insert(
          title: title,
          filePath: '/none/$title.mp4',
          durationMs: 1,
          collectionId: Value(folderId)));

  Future<List<String>> groupNames() async =>
      [for (final g in await db.select(db.groups).get()) g.name]..sort();
  Future<List<String>> folderNames() async =>
      [for (final c in await db.select(db.collections).get()) c.name]..sort();
  Future<List<String>> clipTitles() async =>
      [for (final c in await db.select(db.clips).get()) c.title]..sort();

  /// 화면이 시킨 DB 일이 끝나도록 넘긴다.
  Future<void> settle(WidgetTester tester, {int rounds = 12}) async {
    for (var i = 0; i < rounds; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)));
      await tester.pump(const Duration(milliseconds: 60));
    }
    // 덮개가 닫히는 0.7초와 시트·창의 움직임까지.
    await tester.pump(const Duration(seconds: 1));
  }

  Future<T> io<T>(WidgetTester tester, Future<T> Function() body) async =>
      (await tester.runAsync(body)) as T;

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(440, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(provider.loadGroups);
    await tester.pumpWidget(ChangeNotifierProvider<ClipProvider>.value(
      value: provider,
      child: MaterialApp(
        theme: AppTheme.light,
        scaffoldMessengerKey: scaffoldMessengerKey,
        home: const Scaffold(body: LibraryFolderSection()),
      ),
    ));
    await settle(tester, rounds: 4);
  }

  Finder card(String name) => find.widgetWithText(FolderCard, name);

  /// 오른쪽 아래 메뉴에서 한 줄을 고른다.
  Future<void> menu(WidgetTester tester, String line) async {
    await tester.tap(find.byType(ExpandableActionFab));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, line));
    await tester.pumpAndSettle();
  }

  Future<void> enterGroup(WidgetTester tester, String name) async {
    await tester.tap(card(name));
    await settle(tester, rounds: 6);
  }

  group('보기', () {
    testWidgets("맨 위에는 '모든 폴더'와 그룹들이 있다", (tester) async {
      await io(tester, () async {
        await addGroup('영어');
        await addGroup('일본어');
      });
      await open(tester);

      expect(card('모든 폴더'), findsOneWidget);
      expect(card('영어'), findsOneWidget);
      expect(card('일본어'), findsOneWidget);
      expect(find.text('미디어 보관함'), findsOneWidget);
    });

    testWidgets('그룹을 누르면 그 그룹의 폴더만 보이고 어디인지 적힌다', (tester) async {
      await io(tester, () async {
        final english = await addGroup('영어');
        final japanese = await addGroup('일본어');
        await addFolder('미드', inGroup: english);
        await addFolder('애니', inGroup: japanese);
      });
      await open(tester);
      await enterGroup(tester, '영어');

      expect(card('미드'), findsOneWidget);
      expect(card('애니'), findsNothing);
      expect(card('그룹 내 모든 클립'), findsOneWidget);
      // 빵부스러기에 그룹 이름이 붙는다.
      expect(find.text('영어'), findsOneWidget);
    });
  });

  // 이름을 묻는 창은 **여는 것과 막는 것**까지만 본다. 닫히는 길(추가·바꾸기·
  // 취소·빈 이름)은 지금 디버그에서 예외가 난다 - 닫히는 움직임이 끝나기 전에
  // 입력 컨트롤러를 버린다(결함 후보, refactor-notes 반복 375). 고치면 그
  // 길의 테스트를 여기에 더한다.
  group('이름을 묻는 창', () {
    testWidgets('메뉴에서 그룹 추가를 고르면 이름을 묻는다', (tester) async {
      await open(tester);
      await menu(tester, '그룹 추가');

      expect(find.widgetWithText(AlertDialog, '그룹 추가'), findsOneWidget);
      expect(find.widgetWithText(TextButton, '추가'), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
          isEmpty);
    });

    testWidgets('이미 있는 이름이면 만들지 않고 알리며 창을 그대로 둔다', (tester) async {
      await io(tester, () async {
        await addGroup('영어');
        await addFolder('미드');
      });
      await open(tester);
      await menu(tester, '그룹 추가');

      // 그룹뿐 아니라 폴더 이름과도 겹치면 안 된다. 앞뒤 빈칸은 걷고 본다.
      await tester.enterText(find.byType(TextField), '  미드 ');
      await tester.tap(find.widgetWithText(TextButton, '추가'));
      await settle(tester);

      expect(find.text('같은 이름의 그룹이나 폴더가 이미 있어요.'), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(await io(tester, groupNames), ['영어']);
    });

    testWidgets('길게 누르면 그 그룹의 지금 이름이 채워진 창이 뜬다', (tester) async {
      await io(tester, () async {
        await addGroup('영어');
        await addGroup('일본어');
      });
      await open(tester);
      await tester.longPress(card('일본어'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(AlertDialog, '그룹 이름 바꾸기'), findsOneWidget);
      expect(find.widgetWithText(TextButton, '바꾸기'), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
          '일본어');
    });

    testWidgets("'모든 폴더'는 길게 눌러도 이름을 바꾸는 창이 뜨지 않는다", (tester) async {
      await open(tester);
      await tester.longPress(card('모든 폴더'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('그룹 안에서는 폴더를 더하는 창과 폴더 이름을 바꾸는 창이 뜬다', (tester) async {
      await io(tester, () async {
        final english = await addGroup('영어');
        await addFolder('미드', inGroup: english);
      });
      await open(tester);
      await enterGroup(tester, '영어');

      await tester.longPress(card('미드'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AlertDialog, '폴더 이름 바꾸기'), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
          '미드');
    });
  });

  group('그룹 지우기', () {
    Future<void> seed(WidgetTester tester) => io(tester, () async {
          final english = await addGroup('영어');
          await addGroup('일본어');
          final drama = await addFolder('미드', inGroup: english);
          await addClip(drama, '클립1');
        });

    testWidgets('지우기 모드를 켜야 지울 수 있고, 누르면 묻기만 한다', (tester) async {
      await seed(tester);
      await open(tester);
      await menu(tester, '지우기 모드');
      expect(find.text('지우기 모드 — 폴더를 눌러 지워요'), findsOneWidget);

      await tester.tap(card('영어'));
      await tester.pumpAndSettle();

      expect(find.text('그룹 지우기'), findsOneWidget);
      expect(find.textContaining("'영어' 그룹을 지울까요?"), findsOneWidget);
      expect(await io(tester, groupNames), ['영어', '일본어']);
    });

    testWidgets('취소하면 지우지 않는다', (tester) async {
      await seed(tester);
      await open(tester);
      await menu(tester, '지우기 모드');
      await tester.tap(card('영어'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TextButton, '취소'));
      await settle(tester, rounds: 4);

      expect(await io(tester, groupNames), ['영어', '일본어']);
    });

    // 창이 그렇게 약속한다: '그룹 안의 폴더와 클립은 지워지지 않아요'.
    testWidgets('지우면 누른 그 그룹만 사라지고, 그 안의 폴더와 클립은 남는다', (tester) async {
      await seed(tester);
      await open(tester);
      await menu(tester, '지우기 모드');
      await tester.tap(card('영어'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, '지우기'));
      await settle(tester);

      expect(await io(tester, groupNames), ['일본어']);
      expect(await io(tester, folderNames), ['미드']);
      expect(await io(tester, clipTitles), ['클립1']);
      expect(card('영어'), findsNothing);
      expect(card('일본어'), findsOneWidget);
    });

    testWidgets("지우기 모드에서 '모든 폴더'를 눌러도 아무 일이 없다", (tester) async {
      await seed(tester);
      await open(tester);
      await menu(tester, '지우기 모드');
      await tester.tap(card('모든 폴더'));
      await settle(tester, rounds: 4);

      expect(find.byType(AlertDialog), findsNothing);
      // 들어가지도 않는다.
      expect(card('영어'), findsOneWidget);
      expect(provider.selectedGroupId, isNull);
    });

    testWidgets('완료를 누르면 지우기 모드가 꺼져, 눌러도 지우지 않고 들어간다', (tester) async {
      await seed(tester);
      await open(tester);
      await menu(tester, '지우기 모드');
      await tester.tap(find.widgetWithText(TextButton, '완료'));
      await tester.pump();
      expect(find.text('지우기 모드 — 폴더를 눌러 지워요'), findsNothing);

      await enterGroup(tester, '영어');
      expect(find.byType(AlertDialog), findsNothing);
      expect(card('미드'), findsOneWidget);
    });
  });

  group('폴더 지우기', () {
    Future<void> openInGroup(WidgetTester tester) async {
      await io(tester, () async {
        final english = await addGroup('영어');
        final drama = await addFolder('미드', inGroup: english);
        await addFolder('영드', inGroup: english);
        await addFolder('빈 폴더', inGroup: english);
        await addClip(drama, '클립1');
        await addClip(drama, '클립2');
      });
      await open(tester);
      await enterGroup(tester, '영어');
      await menu(tester, '지우기 모드');
    }

    testWidgets('클립이 든 폴더는 몇 개가 같이 지워지는지, 되돌릴 수 없다는 것을 묻는다', (tester) async {
      await openInGroup(tester);
      await tester.tap(card('미드'));
      await settle(tester, rounds: 4);

      expect(find.text('폴더 지우기'), findsOneWidget);
      expect(find.text("'미드' 폴더와 그 안의 클립 2개를 모두 지울까요?\n\n지우면 되돌릴 수 없어요."),
          findsOneWidget);
      expect(await io(tester, clipTitles), ['클립1', '클립2']);
    });

    testWidgets('빈 폴더는 짧게 묻는다', (tester) async {
      await openInGroup(tester);
      await tester.tap(card('빈 폴더'));
      await settle(tester, rounds: 4);

      expect(find.text("'빈 폴더' 폴더를 지울까요?"), findsOneWidget);
      expect(find.textContaining('되돌릴 수 없어요'), findsNothing);
    });

    testWidgets('취소하면 폴더도 클립도 그대로다', (tester) async {
      await openInGroup(tester);
      await tester.tap(card('미드'));
      await settle(tester, rounds: 4);
      await tester.tap(find.widgetWithText(TextButton, '취소'));
      await settle(tester, rounds: 4);

      expect(await io(tester, folderNames), ['미드', '빈 폴더', '영드']);
      expect(await io(tester, clipTitles), ['클립1', '클립2']);
    });

    testWidgets('지우면 누른 그 폴더와 그 안의 클립만 사라진다', (tester) async {
      await openInGroup(tester);
      await tester.tap(card('미드'));
      await settle(tester, rounds: 4);
      await tester.tap(find.widgetWithText(FilledButton, '지우기'));
      await settle(tester);

      expect(await io(tester, folderNames), ['빈 폴더', '영드']);
      expect(await io(tester, clipTitles), isEmpty);
      expect(await io(tester, groupNames), ['영어']);
      expect(card('미드'), findsNothing);
      expect(card('영드'), findsOneWidget);
    });
  });
}
