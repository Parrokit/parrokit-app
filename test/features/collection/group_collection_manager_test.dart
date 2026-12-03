// 폴더를 그룹에 묶는 창(정리 잡 반복 343).
//
// `GroupCollectionManagerModal`은 저장할 때 그 그룹(또는 폴더)의 소속을
// **통째로 바꿔 적는다.** 테스트는 글만 봤고(`sheet_hidden_toast_test`) 이
// 창은 한 줄도 돌지 않았다(134줄). 깨지면 조용하고 크다 - 지금 소속을 못 읽은
// 채로 저장하면 그 그룹에 든 폴더가 모두 빠진다.
//
// 실행: flutter test test/features/collection/group_collection_manager_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/utils/show_toast.dart';
import 'package:parrokit/core/state/provider/clip_provider.dart';
import 'package:parrokit/data/local/app_database.dart';
import 'package:parrokit/features/collection/library/presentation/widgets/group_collection_manager_modal.dart';
import 'package:provider/provider.dart';

Group _group(int id, String name) =>
    Group(id: id, name: name, storageMode: 'local');
Collection _folder(int id, String name) =>
    Collection(id: id, name: name, storageMode: 'local');

/// 그룹 둘(1 여행, 2 공부), 폴더 셋(11 일본, 12 유럽, 13 회화).
/// 처음 소속: 여행 = {일본, 유럽}, 공부 = {회화}.
class _Clips extends ChangeNotifier implements ClipProvider {
  @override
  List<Group> groups = [_group(1, '여행'), _group(2, '공부')];

  final folders = [_folder(11, '일본'), _folder(12, '유럽'), _folder(13, '회화')];
  final byGroup = <int, List<int>>{
    1: [11, 12],
    2: [13],
  };
  final saved = <String>[];
  bool saveFails = false;

  @override
  Future<List<Collection>> fetchAllCollections() async => folders;

  @override
  Future<List<int>> getCollectionIdsForGroup(int groupId) async =>
      [...?byGroup[groupId]];

  @override
  Future<List<int>> getGroupIdsForCollection(int collectionId) async => [
        for (final entry in byGroup.entries)
          if (entry.value.contains(collectionId)) entry.key,
      ];

  @override
  Future<void> updateCollectionsForGroup(
      int groupId, List<int> collectionIds) async {
    if (saveFails) throw StateError('저장 실패');
    saved.add('group $groupId <- ${[...collectionIds]..sort()}');
  }

  @override
  Future<void> updateGroupsForCollection(
      int collectionId, List<int> groupIds) async {
    if (saveFails) throw StateError('저장 실패');
    saved.add('folder $collectionId <- ${[...groupIds]..sort()}');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Clips clips;

  setUp(() => clips = _Clips());

  Future<void> open(WidgetTester tester,
      {int? groupId, int? collectionId}) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ChangeNotifierProvider<ClipProvider>.value(
      value: clips,
      child: MaterialApp(
        scaffoldMessengerKey: scaffoldMessengerKey,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => GroupCollectionManagerModal(
                  initialGroupId: groupId,
                  initialCollectionId: collectionId,
                ),
              ),
              child: const Text('묶기 열기'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('묶기 열기'));
    await tester.pumpAndSettle();
  }

  bool checked(WidgetTester tester, String name) => tester
      .widget<CheckboxListTile>(find.widgetWithText(CheckboxListTile, name))
      .value!;

  Future<void> toggle(WidgetTester tester, String name) async {
    await tester.tap(find.widgetWithText(CheckboxListTile, name));
    await tester.pump();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  bool open_(WidgetTester tester) => find.text('그룹 기준').evaluate().isNotEmpty;

  group('그룹 기준', () {
    testWidgets('첫 그룹을 고른 채 열고, 그 그룹에 든 폴더만 체크돼 있다', (tester) async {
      await open(tester);
      expect(checked(tester, '일본'), isTrue);
      expect(checked(tester, '유럽'), isTrue);
      expect(checked(tester, '회화'), isFalse);
    });

    testWidgets('그룹을 정해서 열면 그 그룹의 소속을 보여 준다', (tester) async {
      await open(tester, groupId: 2);
      expect(checked(tester, '일본'), isFalse);
      expect(checked(tester, '회화'), isTrue);
    });

    // 가장 큰 사고: 소속을 못 읽은 채로(빈 묶음으로) 저장하면 그 그룹에 든
    // 폴더가 모두 빠진다.
    testWidgets('아무것도 안 바꾸고 저장하면 지금 소속 그대로 적는다', (tester) async {
      await open(tester);
      await tap(tester, '그룹에 저장');
      expect(clips.saved, ['group 1 <- [11, 12]']);
    });

    testWidgets('체크를 바꾸고 저장하면 그 그룹에 바뀐 묶음을 적고, 알리고, 닫는다', (tester) async {
      await open(tester);
      await toggle(tester, '유럽'); // 뺀다
      await toggle(tester, '회화'); // 넣는다
      expect(clips.saved, isEmpty, reason: '저장을 눌러야 적는다');

      await tap(tester, '그룹에 저장');

      expect(clips.saved, ['group 1 <- [11, 13]']);
      expect(find.text('그룹에 담을 폴더를 저장했어요.'), findsOneWidget);
      expect(open_(tester), isFalse);
    });

    testWidgets('다른 그룹을 고르면 그 그룹의 소속으로 다시 읽고, 저장도 그 그룹에 한다', (tester) async {
      await open(tester);
      await tester.tap(find.text('여행'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('공부').last);
      await tester.pumpAndSettle();

      expect(checked(tester, '일본'), isFalse);
      expect(checked(tester, '회화'), isTrue);

      await toggle(tester, '일본');
      await tap(tester, '그룹에 저장');
      expect(clips.saved, ['group 2 <- [11, 13]']);
    });

    // 토스트는 시트 뒤에 깔려 안 보인다(5차 391). 시트 안에 적는다.
    testWidgets('저장하지 못하면 창 안에 적고 닫지 않는다', (tester) async {
      clips.saveFails = true;
      await open(tester);
      await tap(tester, '그룹에 저장');

      expect(
          find.byKey(const ValueKey('group-collection-error')), findsOneWidget);
      expect(find.text(groupCollectionSaveFailed), findsOneWidget);
      expect(open_(tester), isTrue);
      expect(find.text('그룹에 담을 폴더를 저장했어요.'), findsNothing);
    });
  });

  group('폴더 기준', () {
    Future<void> openFolderTab(WidgetTester tester, {int? collectionId}) async {
      await open(tester, collectionId: collectionId);
      await tap(tester, '폴더 기준');
    }

    testWidgets('첫 폴더를 고른 채 열고, 그 폴더가 든 그룹만 체크돼 있다', (tester) async {
      await openFolderTab(tester);
      expect(checked(tester, '여행'), isTrue);
      expect(checked(tester, '공부'), isFalse);
    });

    testWidgets('폴더를 정해서 열면 그 폴더의 소속을 보여 준다', (tester) async {
      await openFolderTab(tester, collectionId: 13);
      expect(checked(tester, '여행'), isFalse);
      expect(checked(tester, '공부'), isTrue);
    });

    testWidgets('체크를 바꾸고 저장하면 그 폴더에 바뀐 그룹을 적고, 알리고, 닫는다', (tester) async {
      await openFolderTab(tester);
      await toggle(tester, '공부');
      await tap(tester, '폴더에 저장');

      expect(clips.saved, ['folder 11 <- [1, 2]']);
      expect(find.text('이 폴더가 들어갈 그룹을 저장했어요.'), findsOneWidget);
      expect(open_(tester), isFalse);
    });

    testWidgets('아무것도 안 바꾸고 저장하면 지금 소속 그대로 적는다', (tester) async {
      await openFolderTab(tester, collectionId: 13);
      await tap(tester, '폴더에 저장');
      expect(clips.saved, ['folder 13 <- [2]']);
    });

    testWidgets('저장하지 못하면 창 안에 적고 닫지 않는다', (tester) async {
      clips.saveFails = true;
      await openFolderTab(tester);
      await tap(tester, '폴더에 저장');

      expect(find.text(groupCollectionSaveFailed), findsOneWidget);
      expect(open_(tester), isTrue);
    });
  });

  // 그룹이 하나도 없으면 고를 그룹이 없다. 저장을 눌러도 아무것도 적지 않는다.
  testWidgets('그룹이 없으면 저장을 눌러도 적지 않는다', (tester) async {
    clips.groups = [];
    await open(tester);
    await tap(tester, '그룹에 저장');
    expect(clips.saved, isEmpty);
    expect(open_(tester), isTrue);
  });
}
