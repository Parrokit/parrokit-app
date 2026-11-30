// 클립을 지우면 딸린 행도 다 지운다(정리 잡 반복 103).
//
// 클립 하나에 딸린 행이 네 가지 더 있다 — 캐시 기록, 원본 참조, 구간, 태그
// 연결. 전에는 이 다섯 줄이 두 곳에 똑같이 있었다. **지우는 표가 한 곳에만
// 늘면, 어느 길로 지웠는지(사용자가 지움 / 원격에서 사라짐)에 따라 고아 행이
// 남는다.**
//
// 실행: flutter test test/core/domain/clip_row_deletion_test.dart
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/utils/clip_row_deletion.dart';
import 'package:parrokit/data/local/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  /// 클립과 딸린 행을 네 가지 다 만든다.
  Future<int> seedClip(String title) async {
    final clipId = await db.into(db.clips).insert(ClipsCompanion.insert(
        title: title, filePath: '/tmp/$title.mp4', durationMs: 1000));
    await db.into(db.clipCacheEntries).insert(ClipCacheEntriesCompanion.insert(
        clipId: clipId,
        provider: 'server',
        ownerScope: 'app_account',
        ownerKey: 'uid',
        filePath: '/tmp/$title.cache'));
    await db.into(db.clipSourceRefs).insert(ClipSourceRefsCompanion.insert(
        clipId: clipId,
        provider: 'server',
        ownerScope: 'app_account',
        ownerKey: 'uid',
        remoteDocId: 'doc-$title'));
    await db.into(db.segments).insert(SegmentsCompanion.insert(
        clipId: clipId,
        startMs: 0,
        endMs: 500,
        original: '원문',
        pron: '발음',
        trans: '해석'));
    final tagId =
        await db.into(db.tags).insert(TagsCompanion.insert(name: 'tag-$title'));
    await db.into(db.clipTags).insert(
        ClipTagsCompanion.insert(clipId: clipId, tagId: tagId));
    return clipId;
  }

  Future<Map<String, int>> counts(int clipId) async => {
        'clips': (await (db.select(db.clips)..where((c) => c.id.equals(clipId)))
                .get())
            .length,
        'cache': (await (db.select(db.clipCacheEntries)
                  ..where((c) => c.clipId.equals(clipId)))
                .get())
            .length,
        'sourceRefs': (await (db.select(db.clipSourceRefs)
                  ..where((c) => c.clipId.equals(clipId)))
                .get())
            .length,
        'segments': (await (db.select(db.segments)
                  ..where((s) => s.clipId.equals(clipId)))
                .get())
            .length,
        'clipTags': (await (db.select(db.clipTags)
                  ..where((ct) => ct.clipId.equals(clipId)))
                .get())
            .length,
      };

  test('클립과 딸린 행 네 가지를 다 지운다', () async {
    final clipId = await seedClip('mine');
    expect(await counts(clipId),
        {'clips': 1, 'cache': 1, 'sourceRefs': 1, 'segments': 1, 'clipTags': 1});

    await deleteClipRows(db, clipId);

    expect(await counts(clipId),
        {'clips': 0, 'cache': 0, 'sourceRefs': 0, 'segments': 0, 'clipTags': 0});
  });

  // 다른 클립의 행을 지우면 남의 자료가 날아간다.
  test('다른 클립의 행은 건드리지 않는다', () async {
    final mine = await seedClip('mine');
    final other = await seedClip('other');

    await deleteClipRows(db, mine);

    expect(await counts(other),
        {'clips': 1, 'cache': 1, 'sourceRefs': 1, 'segments': 1, 'clipTags': 1});
  });

  // 태그 자체는 다른 클립도 쓸 수 있다. 연결만 끊는다.
  test('태그 자체는 지우지 않는다', () async {
    final clipId = await seedClip('mine');
    await deleteClipRows(db, clipId);
    expect(await db.select(db.tags).get(), hasLength(1));
  });

  test('없는 클립을 지워도 터지지 않는다', () async {
    await deleteClipRows(db, 9999);
    expect(await db.select(db.clips).get(), isEmpty);
  });

  group('손으로 적어 둔 곳이 없다', () {
    String code(String path) => File(path)
        .readAsLinesSync()
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');

    // 자리를 이름으로 적으면 목록 밖에 거리가 남아도 통과한다(반복 101).
    // lib 전체를 본다.
    test('클립을 지우는 곳이 lib 전체에 한 곳뿐이다', () {
      final owners = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) {
            final source = code(file.path);
            // 하위 행과 클립을 함께 지우는 자리만 집는다. 구간·태그만 다시
            // 쓰는 자리(클립 수정)는 클립을 지우지 않으므로 걸리지 않는다.
            return source.contains('db.delete(db.clipSourceRefs)') &&
                source.contains('db.delete(db.clips)');
          })
          .map((file) => file.path)
          .toList();
      expect(owners, [
        'lib/core/domain/collection_clip/data/utils/clip_row_deletion.dart',
      ]);
    });

    test('두 길이 다 공용 함수를 부른다', () {
      for (final path in [
        'lib/core/domain/collection_clip/data/repositories/clip_repository_impl.dart',
        'lib/core/domain/collection_clip/data/datasources/clip_remote_library_sync_datasource.dart',
      ]) {
        expect(code(path), contains('deleteClipRows(db, clipId)'), reason: path);
      }
    });

    // `clipTags.clipId`만 `onDelete: KeyAction.cascade`라, 그 줄을 지워도
    // 클립 행을 지울 때 함께 사라진다 — **바깥에서는 차이가 안 보인다.**
    // 나머지 셋(캐시·원본 참조·구간)은 캐스케이드가 없어 반드시 지워야 한다.
    // 그래서 표 목록은 소스로 못 박아 둔다. 하나가 조용히 빠지면 잡힌다.
    test('지우는 표 다섯을 그 차례로 적어 둔다', () {
      final source = code(
          'lib/core/domain/collection_clip/data/utils/clip_row_deletion.dart');
      const tables = [
        'db.delete(db.clipCacheEntries)',
        'db.delete(db.clipSourceRefs)',
        'db.delete(db.segments)',
        'db.delete(db.clipTags)',
        'db.delete(db.clips)',
      ];
      var at = -1;
      for (final table in tables) {
        final next = source.indexOf(table);
        expect(next, greaterThan(at), reason: '$table이 빠졌거나 차례가 틀렸다');
        at = next;
      }
      // 클립은 맨 마지막이다.
      expect(source.indexOf('db.delete(db.clips)'), at);
    });

    // 한 트랜잭션이어야 반만 지워진 클립이 남지 않는다.
    test('한 트랜잭션으로 묶는다', () {
      final source =
          code('lib/core/domain/collection_clip/data/utils/clip_row_deletion.dart');
      expect(source, contains('db.transaction(() async {'));
      expect(source.indexOf('db.transaction('),
          lessThan(source.indexOf('db.delete(db.clipCacheEntries)')));
    });
  });
}
