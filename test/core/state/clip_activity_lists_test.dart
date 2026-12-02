// 보관함 '둘러보기'의 숫자·폴더·최근 본 클립·랜덤 자막·히어로(정리 잡 반복 229).
//
// `clip_activity_provider.dart`는 139줄 중 68줄만 돌았다. 최근 본 기록 적기·정리는
// `clip_recent_views_test.dart`가 묶었고, 남은 것은 목록을 꺼내는 쪽이다(손으로 쓴 SQL).
//
// 묶는 약속:
// - 클립 수·폴더(이름 차례, 클립 수, 저장 위치)는 표가 바뀌면 저절로 따라온다
// - 최근 본 클립 전체 보기: 새로 본 것부터, 개수 제한, 폴더 이름, 썸네일은 한 번 읽어 두고
//   `refreshThumb`나 `invalidateThumb`일 때만 다시 읽는다
// - 랜덤 자막: 없으면 빈 목록, 10개까지 / 히어로: 자막이 있는 클립에서만, 없으면 null
// - 읽는 중 다시 부르면 무시한다
// - **지금 동작(결함 후보): 다른 계정의 서버 클립도 최근 목록·히어로에 나온다**(보관함과 달리 계정을 안 본다)
//
// 실행: flutter test test/core/state/clip_activity_lists_test.dart
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/constants/clip_storage_constants.dart';
import 'package:parrokit/core/domain/collection_clip/domain/repositories/clip_repository.dart';
import 'package:parrokit/core/state/provider/clip_activity_provider.dart';
import 'package:parrokit/data/local/app_database.dart';

class _Repo implements ClipRepository {
  final thumbReads = <int>[];
  @override
  Future<Uint8List?> loadThumbnailBytes(Clip clip) async {
    thumbReads.add(clip.id);
    return Uint8List.fromList([clip.id]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  late AppDatabase db;
  late _Repo repo;
  late ClipActivityProvider p;

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    repo = _Repo();
    p = ClipActivityProvider(db, repo);
  });

  tearDown(() async {
    await pumpEventQueue();
    p.dispose();
    await db.close();
  });

  Future<int> addCollection(String name, {String mode = 'local'}) =>
      db.into(db.collections).insert(
          CollectionsCompanion.insert(name: name, storageMode: Value(mode)));

  Future<int> addClip(String title,
          {int? inCollection,
          String mode = 'local',
          String ownerScope = 'device',
          String? ownerKey}) =>
      db.into(db.clips).insert(ClipsCompanion.insert(
            title: title,
            filePath: '/f/$title.mp4',
            durationMs: 1000,
            collectionId: Value(inCollection),
            storageMode: Value(mode),
            ownerScope: Value(ownerScope),
            ownerKey: Value(ownerKey),
          ));

  Future<void> addSegment(int clipId, String text) =>
      db.into(db.segments).insert(SegmentsCompanion.insert(
          clipId: clipId,
          startMs: 0,
          endMs: 100,
          original: text,
          pron: '',
          trans: ''));

  group('저절로 따라오는 숫자·폴더', () {
    test('클립 수와 폴더(이름 차례, 클립 수, 저장 위치)', () async {
      final tree = await addCollection('나무', mode: 'server');
      final branch = await addCollection('가지');
      await addClip('1', inCollection: tree);
      await addClip('2', inCollection: tree);
      await addClip('떠돌이');
      await pumpEventQueue();
      expect(p.clipCount, 3);
      expect(p.isCounting, isFalse);
      expect(p.collections, [
        (branch, '가지', 'local', 0),
        (tree, '나무', 'server', 2),
      ]);
      expect(p.isLoadingCollections, isFalse);
    });

    test('머리 인사는 한 번만 알린다', () {
      var n = 0;
      p.addListener(() => n++);
      p.markHeaderIntroShown();
      p.markHeaderIntroShown();
      expect(p.headerIntroShown, isTrue);
      expect(n, 1);
    });
  });

  group('최근 본 클립 전체 보기', () {
    test('새로 본 것부터, 개수 제한, 폴더 이름과 썸네일', () async {
      final col = await addCollection('여행');
      final a = await addClip('a', inCollection: col);
      final b = await addClip('b');
      final c = await addClip('c');
      for (final id in [a, b, c, a]) {
        await p.logRecent(id);
      }
      final all = await p.fetchRecentClips();
      expect([for (final r in all) r.$3], ['a', 'c', 'b']);
      expect(all.first.$4, '여행');
      expect(all.first.$2, Uint8List.fromList([a]));
      expect([for (final r in await p.fetchRecentClips(limit: 2)) r.$3],
          ['a', 'c']);
    });

    test('썸네일은 한 번 읽어 두고, 새로 고침·무효화일 때만 다시 읽는다', () async {
      final a = await addClip('a');
      await p.logRecent(a);
      await pumpEventQueue();
      repo.thumbReads.clear();

      await p.fetchRecentClips();
      expect(repo.thumbReads, isEmpty, reason: '최근 6개를 만들 때 읽어 둔 것');
      await p.fetchRecentClips(refreshThumb: true);
      expect(repo.thumbReads, [a]);
      p.invalidateThumb(a);
      await p.fetchRecentClips();
      expect(repo.thumbReads, [a, a]);
    });

    test('본 적 없으면 빈 목록', () async {
      expect(await p.fetchRecentClips(), isEmpty);
    });
  });

  group('랜덤 자막·히어로', () {
    test('자막이 없으면 빈 목록, 10개까지만', () async {
      expect(await p.getRandomSegments(), isEmpty);
      final id = await addClip('a');
      for (var i = 0; i < 3; i++) {
        await addSegment(id, 's$i');
      }
      expect(await p.getRandomSegments(), hasLength(3));
      for (var i = 3; i < 15; i++) {
        await addSegment(id, 's$i');
      }
      expect(await p.getRandomSegments(), hasLength(10));
    });

    test('랜덤 자막 새로 고침은 읽는 동안 다시 불러도 한 번만', () async {
      final id = await addClip('a');
      await addSegment(id, 'hi');
      final states = <bool>[];
      p.addListener(() => states.add(p.loadingRandom));
      final first = p.refreshRandomSegments();
      final second = p.refreshRandomSegments();
      await Future.wait([first, second]);
      expect(p.randomSegments.single.original, 'hi');
      expect(states, [true, false]);
    });

    test('히어로는 자막이 있는 클립에서만, 없으면 null', () async {
      await addClip('자막 없음');
      await p.refreshRandomHeroClip();
      expect(p.heroClip, isNull);
      expect(p.loadingHero, isFalse);

      final col = await addCollection('폴더');
      final id = await addClip('자막 있음', inCollection: col);
      await addSegment(id, 'hi');
      await p.refreshRandomHeroClip();
      expect(p.heroClip, (id, null, '자막 있음', '폴더'));
    });
  });

  group('계정', () {
    test('지금 동작(결함 후보): 다른 계정의 서버 클립도 최근 목록·히어로에 나온다', () async {
      final other = await addClip('남의 것',
          mode: ClipStorageConstants.storageModeServer,
          ownerScope: ClipStorageConstants.ownerScopeAppAccount,
          ownerKey: 'someone-else');
      await addSegment(other, 'hi');
      await p.logRecent(other);
      await pumpEventQueue();
      expect([for (final r in p.recent6) r.$3], ['남의 것']);
      expect([for (final r in await p.fetchRecentClips()) r.$3], ['남의 것']);
      await p.refreshRandomHeroClip();
      expect(p.heroClip?.$3, '남의 것');
      expect(p.clipCount, 1);
    });
  });
}
