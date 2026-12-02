// 클립 ↔ 원격 원본 연결 표(정리 잡 반복 194, 커버리지 17 / 160줄이던 파일).
//
// `clip_source_refs`·`clip_cache_entries`는 클립 하나가 **어느 계정의 어느 원격**에
// 있는지, 이 기기에 받아 둔 파일이 어디인지 적는다. 키는 (클립, 제공자, 주인 범위,
// 주인 키) 넷이다. 여기서 줄을 잘못 지우면 다른 계정의 연결까지 사라지고, 잘못
// 고르면 남의 원본을 내 것으로 본다.
//
// 로그인 계정(`FirebaseAuth.instance`)을 직접 읽는 길(서버 쪽 가시성·현재 주인)은
// 테스트에서 끼울 수 없어 **묶지 못했다** - 드라이브 쪽과 계정이 필요 없는 길만 묶는다.
//
// 실행: flutter test test/core/domain/collection_clip/clip_source_ref_datasource_test.dart
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/constants/clip_storage_constants.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/clip_source_ref_datasource.dart';
import 'package:parrokit/core/infrastructure/services/cloud/google_drive_storage_service.dart';
import 'package:parrokit/data/local/app_database.dart';
import 'package:drift/drift.dart' show Value;

class _Drive extends GoogleDriveStorageService {
  String? account;
  @override
  Future<String?> currentAccountKey() async => account;
}

const _server = ClipStorageConstants.providerServer;
const _drive = ClipStorageConstants.providerGoogleDrive;
const _app = ClipStorageConstants.ownerScopeAppAccount;
const _cloud = ClipStorageConstants.ownerScopeCloudAccount;

void main() {
  late AppDatabase db;
  late _Drive drive;
  late ClipSourceRefDatasource refs;

  Future<int> clip({String storageMode = 'local', String? ownerKey}) =>
      db.into(db.clips).insert(ClipsCompanion.insert(
            title: 'c',
            filePath: '',
            durationMs: 1000,
            storageMode: Value(storageMode),
            ownerKey: Value(ownerKey),
          ));

  Future<void> link(int clipId, String provider, String scope, String key,
          {String doc = 'd'}) =>
      refs.upsertClipSourceRef(
        clipId: clipId,
        provider: provider,
        ownerScope: scope,
        ownerKey: key,
        remoteDocId: doc,
        lastSyncedAt: DateTime(2026),
      );

  Future<void> cache(int clipId, String provider, String scope, String key) =>
      refs.upsertClipCacheEntry(
        clipId: clipId,
        provider: provider,
        ownerScope: scope,
        ownerKey: key,
        filePath: '/f/$clipId-$key',
        storageBytes: 10,
      );

  Future<List<String>> refKeys(int clipId) async => [
        for (final r in await (db.select(db.clipSourceRefs)
              ..where((c) => c.clipId.equals(clipId)))
            .get())
          '${r.provider}/${r.ownerScope}/${r.ownerKey}'
      ]..sort();

  Future<List<String>> cacheKeys(int clipId) async => [
        for (final r in await (db.select(db.clipCacheEntries)
              ..where((c) => c.clipId.equals(clipId)))
            .get())
          '${r.provider}/${r.ownerScope}/${r.ownerKey}'
      ]..sort();

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    drive = _Drive();
    refs = ClipSourceRefDatasource(db, drive);
  });

  tearDown(() => db.close());

  group('저장 방식 → 제공자 → 주인 범위', () {
    test('서버는 앱 계정, 드라이브는 클라우드 계정', () {
      expect(
          refs.providerForStorageMode(ClipStorageConstants.storageModeServer),
          _server);
      expect(
          refs.providerForStorageMode(
              ClipStorageConstants.storageModeGoogleDrive),
          _drive);
      expect(refs.ownerScopeForProvider(_server), _app);
      expect(refs.ownerScopeForProvider(_drive), _cloud);
    });

    test('모르는 값은 던진다(기기 클립에는 원격이 없다)', () {
      expect(() => refs.providerForStorageMode('local'), throwsStateError);
      expect(() => refs.ownerScopeForProvider('ftp'), throwsStateError);
    });

    test('모르는 제공자의 현재 주인은 null', () async {
      expect(await refs.currentOwnerKeyForProvider('ftp'), isNull);
      drive.account = 'me@x';
      expect(await refs.currentOwnerKeyForProvider(_drive), 'me@x');
    });
  });

  group('연결 줄 쓰기·찾기', () {
    test('같은 네 키로 다시 쓰면 덮는다(줄이 늘지 않는다)', () async {
      final id = await clip();
      await link(id, _drive, _cloud, 'me@x', doc: 'old');
      await link(id, _drive, _cloud, 'me@x', doc: 'new');
      expect(await refKeys(id), ['gdrive/cloud_account/me@x']);
      final ref = await refs.getClipSourceRef(
          clipId: id, provider: _drive, ownerScope: _cloud, ownerKey: 'me@x');
      expect(ref!.remoteDocId, 'new');
    });

    test('네 키 중 하나라도 다르면 못 찾는다', () async {
      final id = await clip();
      await link(id, _drive, _cloud, 'me@x');
      expect(
          await refs.getClipSourceRef(
              clipId: id,
              provider: _drive,
              ownerScope: _cloud,
              ownerKey: 'other@x'),
          isNull);
      expect(
          await refs.getClipSourceRef(
              clipId: id,
              provider: _server,
              ownerScope: _cloud,
              ownerKey: 'me@x'),
          isNull);
    });

    test('현재 연결: 기기 클립은 null, 드라이브는 지금 계정 것만', () async {
      final local = await clip();
      expect(
          await refs.getCurrentClipSourceRef((await db.select(db.clips).get())
              .firstWhere((c) => c.id == local)),
          isNull);

      final id = await clip(
          storageMode: ClipStorageConstants.storageModeGoogleDrive,
          ownerKey: 'me@x');
      await link(id, _drive, _cloud, 'me@x', doc: 'mine');
      await link(id, _drive, _cloud, 'other@x', doc: 'theirs');
      final row =
          (await db.select(db.clips).get()).firstWhere((c) => c.id == id);

      drive.account = null;
      expect(await refs.getCurrentClipSourceRef(row), isNull,
          reason: '드라이브에 로그인 안 했으면 아무 것도 내 것이 아니다');
      expect(() => refs.requireCurrentClipSourceRef(row), throwsStateError);

      drive.account = 'me@x';
      expect((await refs.getCurrentClipSourceRef(row))!.remoteDocId, 'mine');
    });
  });

  group('지우기', () {
    test('지금 주인 것만 남기고 다른 계정·제공자 줄은 연결·캐시 둘 다 지운다', () async {
      final id = await clip();
      final other = await clip();
      for (final c in [id, other]) {
        await link(c, _drive, _cloud, 'me@x');
        await link(c, _drive, _cloud, 'old@x');
        await link(c, _server, _app, 'u1');
        await cache(c, _drive, _cloud, 'me@x');
        await cache(c, _server, _app, 'u1');
      }
      await refs.retainOnlyCurrentRemoteRows(
          clipId: id, provider: _drive, ownerScope: _cloud, ownerKey: 'me@x');
      expect(await refKeys(id), ['gdrive/cloud_account/me@x']);
      expect(await cacheKeys(id), ['gdrive/cloud_account/me@x']);
      expect((await refKeys(other)).length, 3, reason: '다른 클립은 그대로');
      expect((await cacheKeys(other)).length, 2);
    });

    test('클립의 원격 줄을 모두 지워도 다른 클립은 그대로', () async {
      final id = await clip();
      final other = await clip();
      for (final c in [id, other]) {
        await link(c, _drive, _cloud, 'me@x');
        await cache(c, _drive, _cloud, 'me@x');
      }
      await refs.deleteAllRemoteRowsForClip(id);
      expect(await refKeys(id), isEmpty);
      expect(await cacheKeys(id), isEmpty);
      expect(await refKeys(other), ['gdrive/cloud_account/me@x']);
      expect(await cacheKeys(other), ['gdrive/cloud_account/me@x']);
    });
  });

  group('캐시 줄', () {
    test('같은 네 키로 다시 쓰면 경로·크기를 덮는다', () async {
      final id = await clip();
      await cache(id, _drive, _cloud, 'me@x');
      await refs.upsertClipCacheEntry(
          clipId: id,
          provider: _drive,
          ownerScope: _cloud,
          ownerKey: 'me@x',
          filePath: '/new',
          storageBytes: 99);
      final entry = await refs.getClipCacheEntry(
          clipId: id, provider: _drive, ownerScope: _cloud, ownerKey: 'me@x');
      expect(entry!.filePath, '/new');
      expect(entry.storageBytes, 99);
      expect(await cacheKeys(id), ['gdrive/cloud_account/me@x']);
    });
  });
}
