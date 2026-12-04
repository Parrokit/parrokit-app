// 보관함 클립 목록 줄의 겉 정보(정리 잡 반복 491): 불러오는 동안의 자리 표시,
// 썸네일을 어디서 가져오는지, 저장 상태 표시.
//
// 깨지면 불러오는 중에 '아직 클립이 없어요'가 잠깐 뜨거나(있던 클립이 사라진
// 줄 안다), 담아 온 썸네일이 있는데 또 읽거나, 백업된 클립이 '이 기기에만'으로
// 보인다.
//
// 실행: flutter test test/features/collection/clip_list_view_rows_test.dart
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/constants/clip_storage_constants.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/state/provider/clip_provider.dart';
import 'package:parrokit/data/local/app_database.dart';
import 'package:parrokit/data/models/clip_item.dart';
import 'package:parrokit/features/collection/library/presentation/providers/tag_filter_provider.dart';
import 'package:parrokit/features/collection/library/presentation/widgets/clip_list_view.dart';
import 'package:parrokit/features/collection/library/presentation/widgets/episode_thumbnail.dart';
import 'package:provider/provider.dart';

ClipItem _item(int id, String title,
        {String mode = ClipStorageConstants.storageModeLocal,
        Uint8List? thumbnail}) =>
    ClipItem(
      clip: Clip(
        id: id,
        title: title,
        filePath: 'clips/$id.mp4',
        ownerScope: 'device',
        storageMode: mode,
        storageBytes: 0,
        durationMs: 6000,
      ),
      tags: const [],
      segments: const [],
      thumbnail: thumbnail,
    );

class _Clips extends ChangeNotifier implements ClipProvider {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Tags extends ChangeNotifier implements TagFilterProvider {
  _Tags(this.isLoading);
  @override
  final bool isLoading;
  @override
  int get resultsVersion => 0;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Future<void> pump(WidgetTester tester, List<ClipItem> items,
      {bool loading = false,
      ImageProvider? Function(ClipItem item)? resolveThumb}) async {
    tester.view.physicalSize = const Size(440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<ClipProvider>.value(value: _Clips()),
        ChangeNotifierProvider<TagFilterProvider>.value(value: _Tags(loading)),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: ClipListView(
              items: items, onOpen: (_) {}, resolveThumb: resolveThumb),
        ),
      ),
    ));
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('불러오는 동안은 빈 안내 대신 자리 표시만 보인다', (tester) async {
    await pump(tester, const [], loading: true);
    expect(find.text('아직 클립이 없어요'), findsNothing);
    expect(find.byType(EpisodeThumbnail), findsNothing);
    await pump(tester, const [], loading: false);
    expect(find.text('아직 클립이 없어요'), findsOneWidget);
  });

  testWidgets('담아 온 썸네일이 있으면 그것을, 없으면 읽어 오는 쪽에 묻는다', (tester) async {
    final asked = <int>[];
    // 1×1 투명 PNG(그림으로 읽혀야 한다).
    final bytes = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==');
    await pump(tester, [
      _item(1, '담아 옴', thumbnail: bytes),
      _item(2, '없음'),
    ], resolveThumb: (item) {
      asked.add(item.clip.id);
      return null;
    });
    expect(asked, [2], reason: '담아 온 줄은 묻지 않는다');
    final thumbs = tester
        .widgetList<EpisodeThumbnail>(find.byType(EpisodeThumbnail))
        .toList();
    expect(thumbs[0].imageProvider, isA<MemoryImage>());
    expect((thumbs[0].imageProvider as MemoryImage).bytes, bytes);
    expect(thumbs[1].imageProvider, isNull);
  });

  testWidgets('저장 상태는 기기·백업·Drive마다 다른 글과 그림으로 보인다', (tester) async {
    await pump(tester, [
      _item(1, '기기', mode: ClipStorageConstants.storageModeLocal),
      _item(2, '서버', mode: ClipStorageConstants.storageModeServer),
      _item(3, '드라이브', mode: ClipStorageConstants.storageModeGoogleDrive),
    ]);
    Finder chipOf(String label, IconData icon) => find.ancestor(
        of: find.byIcon(icon),
        matching: find.ancestor(
            of: find.text(label), matching: find.byType(Container)));
    expect(chipOf('이 기기에만', Icons.phone_iphone_rounded), findsWidgets);
    expect(chipOf('백업됨', Icons.cloud_done_rounded), findsWidgets);
    expect(chipOf('Drive에 있음', Icons.cloud_rounded), findsWidgets);
  });
}
