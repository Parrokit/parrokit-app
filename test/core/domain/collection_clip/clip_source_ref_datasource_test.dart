// 클립 ↔ 원격 원본 연결 표(정리 잡 반복 194, 커버리지 17 / 160줄이던 파일).
//
// `clip_source_refs`·`clip_cache_entries`는 클립 하나가 **어느 계정의 어느 원격**에
// 있는지, 이 기기에 받아 둔 파일이 어디인지 적는다. 키는 (클립, 제공자, 주인 범위,
// 주인 키) 넷이다. 여기서 줄을 잘못 지우면 다른 계정의 연결까지 사라지고, 잘못
// 고르면 남의 원본을 내 것으로 본다.
//
// 반복 195에서 로그인 계정을 받게 하고(`currentUid`) 가시성 규칙 세 벌을
// `isOwnedByCurrentAccount` 한 벌로 모았다. 서버 쪽 가시성도 이제 묶는다.
//
// 실행: flutter test test/core/domain/collection_clip/clip_source_ref_datasource_test.dart
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/constants/clip_storage_constants.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/clip_source_ref_datasource.dart';
import 'package:parrokit/core/infrastructure/services/cloud/google_drive_storage_service.dart';
import 'package:parrokit/data/local/app_database.dart';
import 'package:drift/drift.dart' show Value;

class _Drive extends GoogleDriveStorageService {
  String? account;
  var asked = 0;
  @override
  Future<String?> currentAccountKey() async {
    asked++;
    return account;
  }
}

const _server = ClipStorageConstants.providerServer;
const _drive = ClipStorageConstants.providerGoogleDrive;
const _app = ClipStorageConstants.ownerScopeAppAccount;
const _cloud = ClipStorageConstants.ownerScopeCloudAccount;

void main() {
  late AppDatabase db;
  late _Drive drive;
  late ClipSourceRefDatasource refs;
  String? uid;

  Future<int> clip(
          {String storageMode = 'local',
          String? ownerKey,
          String ownerScope = ClipStorageConstants.ownerScopeDevice}) =>
      db.into(db.clips).insert(ClipsCompanion.insert(
            title: 'c',
            filePath: '',
            durationMs: 1000,
            storageMode: Value(storageMode),
            ownerKey: Value(ownerKey),
            ownerScope: Value(ownerScope),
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
    uid = null;
    refs = ClipSourceRefDatasource(db, drive, currentUid: () => uid);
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

  group('지금 계정 것인가(규칙 한 벌)', () {
    bool owned(String scope, String? key,
            {String? app, String? google, bool device = true}) =>
        isOwnedByCurrentAccount(
            ownerScope: scope,
            ownerKey: key,
            appAccountId: app,
            googleAccountKey: google,
            deviceOwned: device);

    test('범위마다', () {
      expect(owned('device', null), isTrue);
      expect(owned('device', null, device: false), isFalse);
      expect(owned(_app, 'u1', app: 'u1'), isTrue);
      expect(owned(_app, 'u1', app: 'u2'), isFalse);
      expect(owned(_app, 'u1'), isFalse, reason: '로그인 안 했으면 아니다');
      expect(owned(_cloud, 'g', google: 'g'), isTrue);
      expect(owned(_cloud, 'g', google: 'h'), isFalse);
      expect(owned(_cloud, 'g', app: 'g'), isFalse,
          reason: '범위가 다르면 키가 같아도 아니다');
      expect(owned('ftp', 'u1', app: 'u1'), isFalse);
    });

    test('계정이 없을 때 주인 키가 없는 줄도 내 것이 아니다', () {
      expect(owned(_app, null), isFalse);
      expect(owned(_cloud, null), isFalse);
    });
  });

  group('보이는 클립', () {
    late Map<String, int> ids;

    setUp(() async {
      ids = {
        'device': await clip(),
        'mine-server':
            await clip(storageMode: 'server', ownerScope: _app, ownerKey: 'u1'),
        'other-server':
            await clip(storageMode: 'server', ownerScope: _app, ownerKey: 'u2'),
        'mine-drive': await clip(
            storageMode: 'gdrive', ownerScope: _cloud, ownerKey: 'me@x'),
        'other-drive': await clip(
            storageMode: 'gdrive', ownerScope: _cloud, ownerKey: 'old@x'),
      };
      uid = 'u1';
      drive.account = 'me@x';
    });

    Future<Set<String>> visibleNames() async {
      final visible = (await refs.visibleClips()).map((c) => c.id).toSet();
      return {
        for (final e in ids.entries)
          if (visible.contains(e.value)) e.key
      };
    }

    test('기기 것과 지금 두 계정 것만 보인다', () async {
      expect(await visibleNames(), {'device', 'mine-server', 'mine-drive'});
    });

    test('로그아웃하면 기기 것만', () async {
      uid = null;
      drive.account = null;
      expect(await visibleNames(), {'device'});
    });

    test('원격만 고르면 기기 것은 빠지고, 저장 방식으로 거르면 새것부터', () async {
      final remote = (await refs.visibleRemoteClips()).map((c) => c.id).toSet();
      expect(remote, {ids['mine-server'], ids['mine-drive']});
      final server = await refs.visibleClipsByStorageMode('server');
      expect(server.map((c) => c.id), [ids['mine-server']]);
    });

    test('하나씩 물어도 목록과 같은 답, 드라이브 계정은 드라이브 클립일 때만 묻는다', () async {
      final rows = await db.select(db.clips).get();
      final listed = (await refs.visibleClips()).map((c) => c.id).toSet();
      drive.asked = 0;
      for (final row in rows) {
        expect(await refs.isClipVisible(row), listed.contains(row.id),
            reason: '${row.id}');
      }
      expect(drive.asked, 2, reason: '드라이브 클립 둘에서만');
    });

    test('서버 클립의 현재 연결은 지금 앱 계정 것', () async {
      final id = ids['mine-server']!;
      await link(id, _server, _app, 'u1', doc: 'mine');
      await link(id, _server, _app, 'u2', doc: 'theirs');
      final row =
          (await db.select(db.clips).get()).firstWhere((c) => c.id == id);
      expect(await refs.currentOwnerKeyForProvider(_server), 'u1');
      expect((await refs.getCurrentClipSourceRef(row))!.remoteDocId, 'mine');
      uid = null;
      expect(await refs.getCurrentClipSourceRef(row), isNull);
    });
  });

  group('받아 둔 파일(용량에 세는 것)', () {
    late Directory dir;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('cache_entries');
      uid = 'u1';
      drive.account = 'me@x';
    });

    tearDown(() => dir.delete(recursive: true));

    Future<void> cacheAt(int id, String provider, String scope, String key,
        {bool onDisk = true}) async {
      final path = '${dir.path}/$id-$key';
      if (onDisk) await File(path).writeAsString('x');
      await refs.upsertClipCacheEntry(
          clipId: id,
          provider: provider,
          ownerScope: scope,
          ownerKey: key,
          filePath: path,
          storageBytes: 1);
    }

    test('지금 계정 것이고, 보이는 원격 클립이고, 파일이 있는 줄만', () async {
      final mine =
          await clip(storageMode: 'server', ownerScope: _app, ownerKey: 'u1');
      final mineDrive = await clip(
          storageMode: 'gdrive', ownerScope: _cloud, ownerKey: 'me@x');
      final gone =
          await clip(storageMode: 'server', ownerScope: _app, ownerKey: 'u1');
      final hidden =
          await clip(storageMode: 'server', ownerScope: _app, ownerKey: 'u2');
      await cacheAt(mine, _server, _app, 'u1');
      await cacheAt(mineDrive, _drive, _cloud, 'me@x');
      await cacheAt(mine, _server, _app, 'u2'); // 다른 계정 줄
      await cacheAt(gone, _server, _app, 'u1', onDisk: false); // 파일 없음
      await cacheAt(hidden, _server, _app, 'u1'); // 클립이 남의 것
      // 캐시 줄에 기기 범위가 있어도 세지 않는다(deviceOwned: false).
      await cacheAt(
          mine, _server, ClipStorageConstants.ownerScopeDevice, 'dev');
      final entries = await refs.currentCacheEntries();
      expect({for (final e in entries) '${e.clipId}/${e.ownerKey}'},
          {'$mine/u1', '$mineDrive/me@x'});
    });

    test('로그아웃하면 하나도 안 센다', () async {
      final mine =
          await clip(storageMode: 'server', ownerScope: _app, ownerKey: 'u1');
      await cacheAt(mine, _server, _app, 'u1');
      uid = null;
      drive.account = null;
      expect(await refs.currentCacheEntries(), isEmpty);
    });
  });
}
