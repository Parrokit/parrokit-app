// 클립에 태그를 붙이는 일이 한 곳에 있다(정리 잡 반복 313).
//
// '이름으로 찾거나 만들기'가 두 파일에, '클립에 붙이기(이미 붙었으면 그대로)'가
// 세 자리에 똑같이 있었다 — 클립 만들기·고치기, 원격 목록 받기.
//
// 실행: flutter test test/core/domain/clip_tagging_test.dart
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/utils/clip_tagging.dart';
import 'package:parrokit/data/local/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.withExecutor(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> clip() => db.into(db.clips).insert(
      ClipsCompanion.insert(title: 'c', filePath: '/c.mp4', durationMs: 1));

  test('같은 이름이면 같은 태그, 처음이면 만든다', () async {
    final a = await ensureTagId(db, '여행');
    final again = await ensureTagId(db, '여행');
    final b = await ensureTagId(db, '일본');
    expect(again, a);
    expect(b, isNot(a));
    expect((await db.select(db.tags).get()).map((t) => t.name),
        unorderedEquals(['여행', '일본']));
  });

  test('붙이고, 같은 태그를 또 붙여도 한 줄', () async {
    final c = await clip();
    await attachTagToClip(db, c, '여행');
    await attachTagToClip(db, c, '여행');
    await attachTagToClip(db, c, '일본');
    final rows = await db.select(db.clipTags).get();
    expect(rows, hasLength(2));
    expect(rows.every((r) => r.clipId == c), isTrue);
    expect(await db.select(db.tags).get(), hasLength(2));
  });

  test('다른 클립은 같은 태그를 함께 쓴다', () async {
    final c1 = await clip();
    final c2 = await clip();
    await attachTagToClip(db, c1, '여행');
    await attachTagToClip(db, c2, '여행');
    expect(await db.select(db.tags).get(), hasLength(1));
    expect(await db.select(db.clipTags).get(), hasLength(2));
  });

  // 반복 335: 목록에 띄울 클립 묶음을 만드는 세 곳(보관함 Provider, 목록
  // datasource, 쇼츠)이 같은 조회를 따로 적고 있었다.
  group('클립마다 붙은 태그', () {
    test('클립별로 묶어 돌려준다', () async {
      final a = await clip();
      final b = await clip();
      await attachTagToClip(db, a, '여행');
      await attachTagToClip(db, a, '일본');
      await attachTagToClip(db, b, '여행');

      final tags = await tagsByClipId(db, [a, b]);

      expect(tags.keys, unorderedEquals([a, b]));
      expect(tags[a]!.map((t) => t.name), unorderedEquals(['여행', '일본']));
      expect(tags[b]!.map((t) => t.name), ['여행']);
    });

    // 화면은 `tagsByClip[id] ?? const []`로 읽는다. 태그가 없으면 열쇠가 없다.
    test('태그가 없는 클립은 열쇠가 없다', () async {
      final a = await clip();
      final bare = await clip();
      await attachTagToClip(db, a, '여행');

      final tags = await tagsByClipId(db, [a, bare]);

      expect(tags.keys, [a]);
    });

    // 묻지 않은 클립의 태그가 섞이면 다른 사람·다른 자리의 태그가 보인다.
    test('묻지 않은 클립의 태그는 들어오지 않는다', () async {
      final a = await clip();
      final other = await clip();
      await attachTagToClip(db, a, '여행');
      await attachTagToClip(db, other, '비밀');

      final tags = await tagsByClipId(db, [a]);

      expect(tags.keys, [a]);
      expect(tags[a]!.map((t) => t.name), ['여행']);
    });

    test('클립이 없으면 빈 묶음이다', () async {
      await attachTagToClip(db, await clip(), '여행');
      expect(await tagsByClipId(db, const []), isEmpty);
    });

    test('세 곳이 이 함수로 읽고, 손으로 묶는 곳은 없다', () {
      String code(String path) => File(path)
          .readAsLinesSync()
          .where((line) => !line.trimLeft().startsWith('//'))
          .join('\n');
      for (final (path, call) in [
        (
          'lib/core/state/provider/clip_provider.dart',
          'tagsByClip = await tagsByClipId(db, clips.map((c) => c.id));'
        ),
        (
          'lib/core/domain/collection_clip/data/datasources/clip_item_query_datasource.dart',
          'final tagsByClip = await tagsByClipId(db, clips.map((c) => c.id));'
        ),
        (
          'lib/features/collection/clip/shorts/data/shorts_repository.dart',
          'final tagsByClip = await tagsByClipId(pdb, clips.map((c) => c.id));'
        ),
      ]) {
        expect(code(path), contains(call), reason: path);
        expect(code(path), isNot(contains('.putIfAbsent(ct.clipId')),
            reason: path);
      }
      // 클립 id로 태그를 한꺼번에 읽는 조회는 한 곳에만 있다.
      final readers = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) =>
              file.path.endsWith('.dart') && !file.path.endsWith('.g.dart'))
          .where((file) => code(file.path).contains('jt.clipId.isIn('))
          .map((file) => file.path)
          .toList();
      expect(readers,
          ['lib/core/domain/collection_clip/data/utils/clip_tagging.dart']);
    });
  });

  test('태그를 만들고 붙이는 곳은 이 파일뿐이다', () {
    final owners = <String>[];
    for (final file in Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'))) {
      final code = file.readAsStringSync();
      if (code.contains('ClipTagsCompanion.insert(') ||
          code.contains('TagsCompanion.insert(name')) {
        owners.add(file.path);
      }
    }
    expect(owners,
        ['lib/core/domain/collection_clip/data/utils/clip_tagging.dart']);
  });
}
