// 태그 목록 지켜보기: 같은 이름 거르기·차례·쓰는 태그만(정리 잡 반복 263).
//
// `clip_tag_mixin.dart`(28줄 중 25줄 안 돎)는 보관함 태그 거르기 줄을 채운다. 반복 263에서
// 두 갈래에 똑같이 적힌 '같은 이름 거르기 + 이름 차례' 여덟 줄을 `distinctTagsByName` 하나로
// 모았다(동작 같음).
//
// - 같은 이름은 먼저 나온 하나만, 이름 차례로
// - 지켜보기: 태그가 생기면 목록이 따라오고 알린다 / 멈추면 더 안 따라온다
// - 쓰는 태그만(`onlyUsed`): 클립에 붙은 태그만. **지금 부르는 곳은 없다**(보관함 두 화면 모두
//   기본값) — 지우지 않고 적어 둔다
//
// 실행: flutter test test/core/state/clip_tag_mixin_test.dart
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/state/provider/mixins/clip_tag_mixin.dart';
import 'package:parrokit/data/local/app_database.dart';

class _Host extends ChangeNotifier with ClipTagMixin {
  _Host(this.db);
  @override
  final AppDatabase db;
  int notified = 0;
  @override
  void notifyListeners() {
    notified++;
    super.notifyListeners();
  }
}

void main() {
  late AppDatabase db;
  late _Host host;

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    host = _Host(db);
  });

  tearDown(() async {
    host.stopWatchingDistinctTags();
    await db.close();
  });

  Future<int> tag(String name) =>
      db.into(db.tags).insert(TagsCompanion.insert(name: name));
  Future<void> settle() => pumpEventQueue();
  List<String> names() => [for (final t in host.distinctTags) t.name];

  test('같은 이름은 먼저 나온 하나만, 이름 차례로', () {
    const a1 = Tag(id: 1, name: '여름');
    const a2 = Tag(id: 2, name: '여름');
    const b = Tag(id: 3, name: '가을');
    final out = distinctTagsByName([a1, b, a2]);
    expect(out.map((t) => t.name), ['가을', '여름']);
    expect(out.last.id, 1);
  });

  test('지켜보기: 태그가 생기면 따라오고 알린다', () async {
    await tag('여름');
    await tag('가을');
    host.startWatchingDistinctTags();
    await settle();
    expect(names(), ['가을', '여름']);
    final before = host.notified;
    await tag('겨울');
    await settle();
    expect(names(), ['가을', '겨울', '여름']);
    expect(host.notified, greaterThan(before));
  });

  test('멈추면 더 안 따라온다', () async {
    host.startWatchingDistinctTags();
    await settle();
    host.stopWatchingDistinctTags();
    await tag('봄');
    await settle();
    expect(names(), isEmpty);
  });

  test('다시 지켜보면 앞 구독을 닫고 새 갈래로', () async {
    final used = await tag('쓰는 태그');
    await tag('안 쓰는 태그');
    final clip = await db.into(db.clips).insert(
        ClipsCompanion.insert(title: 'c', filePath: '/x.mp4', durationMs: 1));
    await db
        .into(db.clipTags)
        .insert(ClipTagsCompanion.insert(clipId: clip, tagId: used));

    host.startWatchingDistinctTags();
    await settle();
    expect(names(), ['쓰는 태그', '안 쓰는 태그']);

    host.startWatchingDistinctTags(onlyUsed: true);
    await settle();
    expect(names(), ['쓰는 태그']);
    // 앞 구독이 살아 있으면 태그가 바뀔 때 두 갈래가 함께 알린다.
    final before = host.notified;
    await tag('새 태그');
    await settle();
    expect(names(), ['쓰는 태그']);
    expect(host.notified, before + 1, reason: '지금 갈래 하나만 알린다');
  });

  test('쓰는 태그만: 여러 클립에 붙어도 한 번', () async {
    final t = await tag('여름');
    for (var i = 0; i < 2; i++) {
      final clip = await db.into(db.clips).insert(ClipsCompanion.insert(
          title: 'c$i', filePath: '/x$i.mp4', durationMs: 1));
      await db
          .into(db.clipTags)
          .insert(ClipTagsCompanion.insert(clipId: clip, tagId: t));
    }
    host.startWatchingDistinctTags(onlyUsed: true);
    await settle();
    expect(names(), ['여름']);
  });
}
