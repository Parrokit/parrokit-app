// 태그 거르기의 클립 캐시: 지켜보며 비우기·썸네일·동시 만들기·한도(정리 잡 반복 268).
//
// `tag_filter_provider_test`는 거르기 결과와 태그 색인을 봤다. 만들어 둔 클립 항목(캐시)을
// **언제 버리는지**는 돌지 않았다. 틀리면 구간을 고쳤는데 거르기 화면에 옛 구간이 남는다.
//
// - 지켜보는 중 구간이 바뀌면 그 클립 항목을 버려 다음에 새로 만든다
// - 지켜보는 중 클립을 지우면 태그 색인에서도 빠진다
// - 썸네일 파일이 있으면 그 바이트를 쓰고 이미지도 준다(상대 경로는 문서 폴더 기준)
// - 같은 클립을 동시에 두 번 찾으면 한 번만 만든다
// - 캐시는 400개까지, 넘으면 가장 오래 안 쓴 것부터 버린다
//
// 실행: flutter test test/features/collection/library/tag_filter_cache_test.dart
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/data/local/app_database.dart';
import 'package:parrokit/features/collection/library/presentation/providers/tag_filter_provider.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _Paths extends PathProviderPlatform with MockPlatformInterfaceMixin {
  _Paths(this.docs);
  final String docs;
  @override
  Future<String?> getApplicationDocumentsPath() async => docs;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late TagFilterProvider filter;
  late Directory docs;
  late int tagId;

  setUp(() async {
    docs = await Directory.systemTemp.createTemp('tag_cache');
    PathProviderPlatform.instance = _Paths(docs.path);
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    filter = TagFilterProvider(db);
    tagId = await db.into(db.tags).insert(TagsCompanion.insert(name: '여름'));
  });

  tearDown(() async {
    filter.dispose();
    await db.close();
    await docs.delete(recursive: true);
  });

  Future<int> clip(String title, {String? thumb, bool tagged = true}) async {
    final id = await db.into(db.clips).insert(ClipsCompanion.insert(
        title: title,
        filePath: '/nope.mp4',
        durationMs: 1,
        thumbnailFilePath: Value(thumb)));
    if (tagged) {
      await db
          .into(db.clipTags)
          .insert(ClipTagsCompanion.insert(clipId: id, tagId: tagId));
    }
    return id;
  }

  Future<void> settle() => pumpEventQueue(times: 50);

  test('지켜보는 중 구간이 바뀌면 그 클립을 새로 만든다', () async {
    final id = await clip('a');
    final seg = await db.into(db.segments).insert(SegmentsCompanion.insert(
        clipId: id, startMs: 0, endMs: 1, original: '옛', pron: '', trans: ''));
    await filter.startWatching();
    await filter.applyOrByTagNames(['여름']);
    final first = (await filter.fetchItemsForCurrentFilter()).single;
    expect(first.segments.single.original, '옛');

    await (db.update(db.segments)..where((s) => s.id.equals(seg)))
        .write(const SegmentsCompanion(original: Value('새')));
    await settle();
    final again = (await filter.fetchItemsForCurrentFilter()).single;
    expect(again.segments.single.original, '새');
  });

  test('지켜보지 않으면 만들어 둔 것을 그대로 쓴다', () async {
    final id = await clip('a');
    filter.filteredClipIds = [id];
    final first = (await filter.fetchItemsForCurrentFilter()).single;
    final again = (await filter.fetchItemsForCurrentFilter()).single;
    expect(identical(first, again), isTrue);
  });

  test('지켜보는 중 클립을 지우면 다음 거르기에서 빠진다', () async {
    final a = await clip('a');
    final b = await clip('b');
    await filter.startWatching();
    expect(await filter.applyOrByTagNames(['여름']), [a, b]);
    await db.delete(db.clipTags).go();
    await (db.delete(db.clips)..where((c) => c.id.equals(a))).go();
    await db
        .into(db.clipTags)
        .insert(ClipTagsCompanion.insert(clipId: b, tagId: tagId));
    await settle();
    expect(await filter.applyOrByTagNames(['여름']), [b]);
  });

  group('썸네일', () {
    test('파일이 있으면 그 바이트를 쓰고 이미지도 준다', () async {
      final file = File('${docs.path}/t.jpg')..writeAsBytesSync([1, 2, 3]);
      final id = await clip('a', thumb: file.path);
      filter.filteredClipIds = [id];
      final item = (await filter.fetchItemsForCurrentFilter()).single;
      expect(item.thumbnail, [1, 2, 3]);
      expect(filter.imageProviderFor(id), isNotNull);
    });

    test('상대 경로는 문서 폴더 기준', () async {
      File('${docs.path}/thumbs/t.jpg')
        ..createSync(recursive: true)
        ..writeAsBytesSync([9]);
      final id = await clip('a', thumb: 'thumbs/t.jpg');
      filter.filteredClipIds = [id];
      expect((await filter.fetchItemsForCurrentFilter()).single.thumbnail, [9]);
    });

    test('없으면 썸네일도 이미지도 없다(영상에서 뽑기도 실패)', () async {
      final id = await clip('a', thumb: '${docs.path}/none.jpg');
      filter.filteredClipIds = [id];
      expect(
          (await filter.fetchItemsForCurrentFilter()).single.thumbnail, isNull);
      expect(filter.imageProviderFor(id), isNull);
    });
  });

  test('같은 클립을 동시에 찾으면 한 번만 만든다', () async {
    final id = await clip('a');
    filter.filteredClipIds = [id];
    final results = await Future.wait([
      filter.fetchItemsForCurrentFilter(),
      filter.fetchItemsForCurrentFilter(),
    ]);
    expect(identical(results[0].single, results[1].single), isTrue);
  });

  test('캐시는 400개까지, 넘으면 가장 오래 안 쓴 것부터 버린다', () async {
    final ids = [
      for (var i = 0; i < 401; i++) await clip('c$i', tagged: false)
    ];
    filter.filteredClipIds = [ids.first];
    final oldest = (await filter.fetchItemsForCurrentFilter()).single;
    filter.filteredClipIds = [ids[1]];
    final second = (await filter.fetchItemsForCurrentFilter()).single;
    // 가장 오래된 것을 다시 써서 '최근'으로 올린다.
    filter.filteredClipIds = [ids.first];
    await filter.fetchItemsForCurrentFilter();
    filter.filteredClipIds = ids.sublist(2);
    await filter.fetchItemsForCurrentFilter();

    filter.filteredClipIds = [ids.first];
    expect(
        identical((await filter.fetchItemsForCurrentFilter()).single, oldest),
        isTrue,
        reason: '다시 쓴 것은 남는다');
    filter.filteredClipIds = [ids[1]];
    expect(
        identical((await filter.fetchItemsForCurrentFilter()).single, second),
        isFalse,
        reason: '가장 오래 안 쓴 것은 버려져 새로 만든다');
  });
}
