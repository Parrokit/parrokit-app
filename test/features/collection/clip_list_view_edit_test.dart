// 보관함 클립 줄의 '편집'(정리 잡 반복 449).
//
// 편집 화면에 보던 콜렉션 이름을 넘기고, 고치고 돌아오면 콜렉션 목록으로
// 돌아가 다시 읽는다. 이 자리는 테스트로 돈 적이 없었고, 이름을 찾는 줄이
// `collections.cast<dynamic>()`으로 타입을 버리고 `c.id as int`로 되읽었다
// (lib에서 하나뿐). 타입 있는 조회로 바꾸며 이 테스트로 묶는다.
//
// 실행: flutter test test/features/collection/clip_list_view_edit_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:parrokit/core/app/router/app_routes.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/state/provider/clip_provider.dart';
import 'package:parrokit/data/local/app_database.dart';
import 'package:parrokit/data/models/clip_item.dart';
import 'package:parrokit/features/collection/library/presentation/providers/tag_filter_provider.dart';
import 'package:parrokit/features/collection/library/presentation/widgets/clip_list_view.dart';
import 'package:parrokit/features/collection/library/presentation/widgets/swipe_action_tile.dart';
import 'package:provider/provider.dart';

ClipItem _item(int id, String title) => ClipItem(
      clip: Clip(
        id: id,
        title: title,
        filePath: 'clips/$id.mp4',
        ownerScope: 'device',
        storageMode: 'local',
        storageBytes: 0,
        durationMs: 6000,
      ),
      tags: const [],
      segments: const [],
    );

class _Clips extends ChangeNotifier implements ClipProvider {
  @override
  int? selectedCollectionId;
  @override
  List<Collection> collections = const [
    Collection(id: 1, name: '여행', storageMode: 'local'),
    Collection(id: 2, name: '드라마 & 영화', storageMode: 'local'),
  ];
  final calls = <String>[];

  @override
  void backToCollections() => calls.add('back');
  @override
  Future<void> loadCollections() async => calls.add('load');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Tags extends ChangeNotifier implements TagFilterProvider {
  @override
  int get resultsVersion => 0;
  @override
  bool get isLoading => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Clips clips;
  late Uri? opened;
  late bool? editResult;

  setUp(() {
    clips = _Clips();
    opened = null;
    editResult = true;
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => Scaffold(
            body: ClipListView(items: [_item(7, '도쿄 타워')], onOpen: (_) {})),
      ),
      GoRoute(
        path: '${AppRoutes.clipsPath}/${AppRoutes.clipsEditPath}',
        builder: (context, state) {
          opened = state.uri;
          return Scaffold(
            body: TextButton(
                onPressed: () => context.pop(editResult),
                child: const Text('돌아가기')),
          );
        },
      ),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<ClipProvider>.value(value: clips),
        ChangeNotifierProvider<TagFilterProvider>.value(value: _Tags()),
      ],
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ));
    await tester.pumpAndSettle();
  }

  /// 줄을 밀어 '편집'을 누르고 편집 화면에서 돌아온다.
  Future<void> editAndReturn(WidgetTester tester) async {
    await tester.drag(
        find.descendant(
            of: find.byType(SwipeActionTile), matching: find.text('도쿄 타워')),
        const Offset(-300, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('편집'));
    await tester.pumpAndSettle();
    expect(opened, isNotNull, reason: '편집 화면이 열려야 한다');
    await tester.tap(find.text('돌아가기'));
    await tester.pumpAndSettle();
  }

  testWidgets('보던 콜렉션 이름을 넘기고, 고쳤으면 콜렉션 목록으로 돌아가 다시 읽는다',
      (tester) async {
    clips.selectedCollectionId = 2;
    await pump(tester);
    await editAndReturn(tester);

    expect(opened!.queryParameters[AppRoutes.clipIdQuery], '7');
    expect(opened!.queryParameters[AppRoutes.collectionNameQuery], '드라마 & 영화');
    expect(clips.calls, ['back', 'load']);
  });

  testWidgets('고른 콜렉션이 없거나 목록에 없으면 이름을 안 넘긴다', (tester) async {
    for (final selected in [null, 99]) {
      clips.selectedCollectionId = selected;
      await pump(tester);
      await editAndReturn(tester);
      expect(opened!.queryParameters.containsKey(AppRoutes.collectionNameQuery),
          isFalse,
          reason: 'selected=$selected');
      expect(opened!.queryParameters[AppRoutes.clipIdQuery], '7');
    }
  });

  testWidgets('고치지 않고 돌아오면 목록을 건드리지 않는다', (tester) async {
    editResult = false;
    await pump(tester);
    await editAndReturn(tester);
    expect(clips.calls, isEmpty);
  });
}
