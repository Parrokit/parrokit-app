// 태그 거르기가 지켜보는 중 태그가 바뀌거나 다시 지켜보기 시작할 때(정리 잡 반복 520).
//
// 구간이 바뀌거나 클립을 지울 때는 `tag_filter_cache_test`가 본다. 남은 것:
// - 만들어 둔 클립에 태그를 달거나 떼면 그 항목을 버리고 알린다(안 그러면
//   거르기 화면의 태그 줄이 옛것으로 남는다)
// - 안 만들어 둔 클립의 태그만 바뀌면 알리지 않는다(쓸데없이 다시 그리지 않게)
// - 보관함 화면을 다시 열어 지켜보기를 새로 시작할 때 이미 고른 태그가 있으면
//   바로 결과를 채운다(300ms 기다리지 않는다). 고른 태그가 없으면 안 채운다
//
// 실행: flutter test test/features/collection/library/tag_filter_watch_test.dart
import 'dart:io';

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
  late int summer;
  late int winter;

  setUp(() async {
    docs = await Directory.systemTemp.createTemp('tag_watch');
    PathProviderPlatform.instance = _Paths(docs.path);
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    filter = TagFilterProvider(db);
    summer = await db.into(db.tags).insert(TagsCompanion.insert(name: '여름'));
    winter = await db.into(db.tags).insert(TagsCompanion.insert(name: '겨울'));
  });

  tearDown(() async {
    filter.dispose();
    await db.close();
    await docs.delete(recursive: true);
  });

  Future<int> clip(String title) =>
      db.into(db.clips).insert(ClipsCompanion.insert(
          title: title, filePath: '/nope.mp4', durationMs: 1));

  Future<void> tag(int clipId, int tagId) => db
      .into(db.clipTags)
      .insert(ClipTagsCompanion.insert(clipId: clipId, tagId: tagId));

  Future<void> settle() => pumpEventQueue(times: 50);

  test('만들어 둔 클립에 태그를 달면 그 항목을 새로 만들고 알린다', () async {
    final id = await clip('a');
    await tag(id, summer);
    await filter.startWatching();
    await settle();
    await filter.applyOrByTagNames(['여름']);
    final first = (await filter.fetchItemsForCurrentFilter()).single;
    expect(first.tags.map((t) => t.name), ['여름']);

    var heard = 0;
    filter.addListener(() => heard++);
    await tag(id, winter);
    await settle();
    expect(heard, greaterThan(0));
    final again = (await filter.fetchItemsForCurrentFilter()).single;
    expect(again.tags.map((t) => t.name).toSet(), {'여름', '겨울'});
  });

  // 태그 줄은 한꺼번에 다시 온다. 그래서 태그가 달린 만들어 둔 클립은 어느
  // 태그가 바뀌든 다 새로 만든다(지금 동작 - 거칠지만 틀리지 않는다).
  // 태그 없는 클립만 만들어 둔 때는 다른 클립의 태그가 바뀌어도 그대로다.
  test('만들어 둔 클립과 상관없는 태그만 바뀌면 알리지 않는다', () async {
    final a = await clip('a');
    final b = await clip('b');
    await filter.startWatching();
    await settle();
    filter.filteredClipIds = [a];
    final first = (await filter.fetchItemsForCurrentFilter()).single;

    var heard = 0;
    filter.addListener(() => heard++);
    await tag(b, winter);
    await settle();
    expect(heard, 0);
    final again = (await filter.fetchItemsForCurrentFilter()).single;
    expect(identical(first, again), isTrue, reason: '버리지 않았다');
  });

  test('다시 지켜보기 시작할 때 고른 태그가 있으면 바로 결과를 채운다', () async {
    final id = await clip('a');
    await tag(id, summer);
    filter.addTag('여름'); // 300ms 뒤 거르기가 걸려 있다
    filter.filteredClipIds = [id];
    expect(filter.items, isEmpty);

    await filter.startWatching();
    expect(filter.items.map((i) => i.clip.id), [id], reason: '300ms를 기다리지 않는다');
  });

  test('고른 태그가 없으면 지켜보기 시작만으로 결과를 채우지 않는다', () async {
    final id = await clip('a');
    filter.filteredClipIds = [id];
    await filter.startWatching();
    expect(filter.items, isEmpty);
  });

  // 구간이 바뀌면 알리는지(정리 잡 반복 910). 캐시 테스트는 항목을 새로 만드는지만
  // 보고 알림은 안 봐서 `if (dirty.isNotEmpty) notifyListeners()`를 뒤집어도
  // 통과했다 - 그러면 만들어 둔 클립의 자막을 고쳐도 거르기 화면이 다시 그려지지
  // 않고, 상관없는 클립의 구간이 바뀔 때만 다시 그린다.
  test('만들어 둔 클립의 구간이 바뀌면 알리고, 상관없는 클립이면 알리지 않는다', () async {
    final a = await clip('a');
    final b = await clip('b');
    await filter.startWatching();
    await settle();
    filter.filteredClipIds = [a];
    await filter.fetchItemsForCurrentFilter();

    var heard = 0;
    filter.addListener(() => heard++);
    await db.into(db.segments).insert(SegmentsCompanion.insert(
        clipId: b, startMs: 0, endMs: 1, original: 'b', pron: '', trans: ''));
    await settle();
    expect(heard, 0, reason: '만들어 두지 않은 클립');

    await db.into(db.segments).insert(SegmentsCompanion.insert(
        clipId: a, startMs: 0, endMs: 1, original: 'a', pron: '', trans: ''));
    await settle();
    expect(heard, greaterThan(0), reason: '만들어 둔 클립');
  });
}
