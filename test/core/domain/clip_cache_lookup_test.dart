// 받아 둔 클립 파일(캐시) 한 줄을 찾는 조회는 한 곳이다(정리 잡 반복 336).
//
// '클립·제공자·주인 범위·주인 열쇠 넷이 모두 맞는 한 줄'을 찾는 같은 조회가
// 세 곳에 있었다 - 원본 정보 datasource, 보관함 Provider, 쇼츠. 조건 하나만
// 빠져도 다른 계정이 받아 둔 파일을 내 것으로 읽는다. 기기를 같이 쓰는 두
// 계정이 서로의 서버 클립 파일을 보게 된다.
//
// 실행: flutter test test/core/domain/clip_cache_lookup_test.dart
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/utils/clip_cache_lookup.dart';
import 'package:parrokit/data/local/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.withExecutor(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<Clip> clip(String storageMode) async {
    final id = await db.into(db.clips).insert(ClipsCompanion.insert(
        title: 'c',
        filePath: 'remote/c.mp4',
        durationMs: 1,
        storageMode: Value(storageMode)));
    return (db.select(db.clips)..where((c) => c.id.equals(id))).getSingle();
  }

  Future<void> cache(
    int clipId, {
    required String provider,
    required String ownerScope,
    required String ownerKey,
    required String filePath,
  }) =>
      db.into(db.clipCacheEntries).insert(ClipCacheEntriesCompanion.insert(
          clipId: clipId,
          provider: provider,
          ownerScope: ownerScope,
          ownerKey: ownerKey,
          filePath: filePath));

  group('넷이 모두 맞는 한 줄', () {
    late Clip mine;
    setUp(() async {
      mine = await clip('server');
      await cache(mine.id,
          provider: 'server',
          ownerScope: 'app_account',
          ownerKey: 'u1',
          filePath: 'cache/u1.mp4');
    });

    Future<ClipCacheEntry?> find({
      int? clipId,
      String provider = 'server',
      String ownerScope = 'app_account',
      String ownerKey = 'u1',
    }) =>
        findClipCacheEntry(db,
            clipId: clipId ?? mine.id,
            provider: provider,
            ownerScope: ownerScope,
            ownerKey: ownerKey);

    test('다 맞으면 찾는다', () async {
      expect((await find())?.filePath, 'cache/u1.mp4');
    });

    test('하나라도 다르면 못 찾는다', () async {
      final other = await clip('server');
      expect(await find(clipId: other.id), isNull, reason: '다른 클립');
      expect(await find(provider: 'gdrive'), isNull, reason: '다른 제공자');
      expect(await find(ownerScope: 'cloud_account'), isNull,
          reason: '다른 주인 범위');
      expect(await find(ownerKey: 'u2'), isNull, reason: '다른 계정');
    });

    // 한 기기를 두 계정이 쓰면 같은 클립에 캐시 줄이 둘이다.
    test('같은 클립을 두 계정이 받아 뒀으면 묻는 계정 것을 준다', () async {
      await cache(mine.id,
          provider: 'server',
          ownerScope: 'app_account',
          ownerKey: 'u2',
          filePath: 'cache/u2.mp4');
      expect((await find(ownerKey: 'u1'))?.filePath, 'cache/u1.mp4');
      expect((await find(ownerKey: 'u2'))?.filePath, 'cache/u2.mp4');
    });
  });

  // 보관함 목록과 쇼츠가 쓰는 길. 저장 방식에서 제공자와 주인 범위를 고른다.
  group('앱 계정으로 찾기', () {
    test('서버 클립은 app_account 범위에서 찾는다', () async {
      final c = await clip('server');
      await cache(c.id,
          provider: 'server',
          ownerScope: 'app_account',
          ownerKey: 'u1',
          filePath: 'cache/server.mp4');
      expect((await clipCacheEntryForAccount(db, c, 'u1'))?.filePath,
          'cache/server.mp4');
      expect(await clipCacheEntryForAccount(db, c, 'u2'), isNull);
    });

    test('Drive 클립은 cloud_account 범위에서 찾는다', () async {
      final c = await clip('gdrive');
      await cache(c.id,
          provider: 'gdrive',
          ownerScope: 'cloud_account',
          ownerKey: 'u1',
          filePath: 'cache/drive.mp4');
      // 같은 열쇠라도 범위가 app_account면 Drive 클립의 것이 아니다.
      final appScoped = await clip('gdrive');
      await cache(appScoped.id,
          provider: 'gdrive',
          ownerScope: 'app_account',
          ownerKey: 'u1',
          filePath: 'cache/wrong-scope.mp4');

      expect((await clipCacheEntryForAccount(db, c, 'u1'))?.filePath,
          'cache/drive.mp4');
      expect(await clipCacheEntryForAccount(db, appScoped, 'u1'), isNull);
    });

    // 지금 동작: 이 길은 Drive 클립도 **앱 계정 id**로 묻는다. Drive 캐시는
    // Google 계정 열쇠로 적히므로(받는 쪽은 원본 정보 datasource를 거친다)
    // 그렇게 적힌 줄은 여기서 못 찾는다.
    test('지금 동작: Google 계정 열쇠로 적힌 Drive 캐시는 앱 계정 id로 못 찾는다', () async {
      final c = await clip('gdrive');
      await cache(c.id,
          provider: 'gdrive',
          ownerScope: 'cloud_account',
          ownerKey: 'me@gmail.com',
          filePath: 'cache/drive.mp4');
      expect(await clipCacheEntryForAccount(db, c, 'u1'), isNull);
    });
  });

  test('세 곳이 이 조회를 쓰고, 손으로 적은 곳은 없다', () {
    String code(String path) => File(path)
        .readAsLinesSync()
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');
    const util =
        'lib/core/domain/collection_clip/data/utils/clip_cache_lookup.dart';

    expect(
        code(
            'lib/core/domain/collection_clip/data/datasources/clip_source_ref_datasource.dart'),
        contains('return findClipCacheEntry('));
    expect(
        code('lib/core/state/provider/clip_provider.dart')
            .replaceAll(RegExp(r'\s+'), ' '),
        contains('await clipCacheEntryForAccount(db, c, currentAccountId);'));
    expect(
        code('lib/features/collection/clip/shorts/data/shorts_repository.dart')
            .replaceAll(RegExp(r'\s+'), ' '),
        contains('await clipCacheEntryForAccount(pdb, c, currentAccountId);'));

    // 캐시 표에서 '한 줄'을 고르는(limit 1) 조회는 이 파일에만 있다.
    final single = RegExp(r'select\(\w+\.clipCacheEntries\)[^;]*?limit\(1\)',
        dotAll: true);
    final owners = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((file) =>
            file.path.endsWith('.dart') && !file.path.endsWith('.g.dart'))
        .where((file) => single.hasMatch(code(file.path)))
        .map((file) => file.path)
        .toList();
    expect(owners, [util]);
  });
}
