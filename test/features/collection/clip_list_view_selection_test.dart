// 보관함 클립 목록의 고르기 모드 줄(정리 잡 반복 453).
//
// 여러 클립을 골라 옮길 때 쓰는 줄이다. 테스트가 없었고, 태그를 `List<dynamic>`으로
// 받아 `t.name`을 dynamic으로 읽었다 - 이름을 틀려도 컴파일이 못 잡고 고르기
// 화면이 실행 중에 넘어진다. `List<Tag>`로 바꾸며 이 테스트로 묶는다.
//
// 실행: flutter test test/features/collection/clip_list_view_selection_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/data/local/app_database.dart';
import 'package:parrokit/data/models/clip_item.dart';
import 'package:parrokit/features/collection/library/presentation/providers/tag_filter_provider.dart';
import 'package:parrokit/features/collection/library/presentation/widgets/clip_list_view.dart';
import 'package:provider/provider.dart';

ClipItem _item(int id, String title, List<String> tags) => ClipItem(
      clip: Clip(
        id: id,
        title: title,
        filePath: 'clips/$id.mp4',
        ownerScope: 'device',
        storageMode: 'local',
        storageBytes: 0,
        durationMs: 6000,
      ),
      tags: [
        for (var i = 0; i < tags.length; i++)
          Tag(id: id * 10 + i, name: tags[i])
      ],
      segments: const [],
    );

class _Tags extends ChangeNotifier implements TagFilterProvider {
  @override
  int get resultsVersion => 0;
  @override
  bool get isLoading => false;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Future<void> pump(WidgetTester tester, List<ClipItem> items,
      {Set<int> selected = const {}, ValueChanged<ClipItem>? onToggle}) async {
    tester.view.physicalSize = const Size(440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ChangeNotifierProvider<TagFilterProvider>.value(
      value: _Tags(),
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: ClipListView(
            items: items,
            onOpen: (_) {},
            selectionMode: true,
            selectedClipIds: selected,
            onToggleSelection: onToggle,
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('태그 이름을 앞에서 넷까지 보인다', (tester) async {
    await pump(tester, [
      _item(1, '도쿄 타워', ['여행', '일본', '야경', '탑', '다섯째']),
    ]);
    for (final name in ['여행', '일본', '야경', '탑']) {
      expect(find.text('#$name'), findsOneWidget, reason: name);
    }
    expect(find.text('#다섯째'), findsNothing);
  });

  testWidgets('누르면 그 클립을 고른다고 알린다', (tester) async {
    final toggled = <int>[];
    await pump(
        tester,
        [
          _item(1, '도쿄 타워', []),
          _item(2, '교토 골목', ['절'])
        ],
        selected: {2},
        onToggle: (item) => toggled.add(item.clip.id));
    await tester.tap(find.text('교토 골목'));
    await tester.tap(find.text('도쿄 타워'));
    expect(toggled, [2, 1]);
    expect(find.text('#절'), findsOneWidget);
  });

  // 값으로는 dynamic과 Tag를 가를 수 없다(둘 다 같은 글을 그린다). 그래서
  // 선언을 본다. 되돌리면 이름을 틀려도 컴파일이 못 잡는다.
  test('고르기 줄은 태그를 Tag로 받는다', () {
    final source = File(
            'lib/features/collection/library/presentation/widgets/clip_list_view.dart')
        .readAsStringSync();
    expect(source, contains('final List<Tag> tags;'));
    expect(source, isNot(contains('List<dynamic>')));
  });

  // 반복 715: 고르기 줄의 보관 자리 칩(`storageChip != null`이면 단다)을
  // `==`로 바꿔도 통과했다. 그러면 칩이 늘 빠지고, 칩이 없는 클립에선 넘어진다.
  testWidgets('보관 자리 칩을 달고, 모르는 자리면 칩 없이 그린다', (tester) async {
    final odd = _item(2, '두번째', const []);
    await pump(tester, [
      _item(1, '첫번째', const []),
      ClipItem(
          clip: odd.clip.copyWith(storageMode: 'somewhere'),
          tags: odd.tags,
          segments: odd.segments),
    ]);

    expect(find.text('이 기기에만'), findsOneWidget);
    expect(find.text('두번째'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
