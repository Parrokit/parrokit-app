// 클립·콜렉션 지우기와 옮기기 손잡이(정리 잡 반복 217, `clip_action_mixin` 커버리지 0 / 56줄).
//
// 화면이 부르는 손잡이다. 지운 뒤 **어느 화면을 다시 불러올지**(가상 '모든 클립' 보기 / 남은
// 콜렉션 / 그룹), 옮기기·캐시 비우기가 실패하면 **던지지 않고 false**, 성공하면 용량을 다시 센다.
//
// 실행: flutter test test/core/state/clip_action_mixin_test.dart
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/library_entity_sync_coordinator.dart';
import 'package:parrokit/core/domain/collection_clip/domain/repositories/clip_migration_repository.dart';
import 'package:parrokit/core/domain/collection_clip/domain/repositories/clip_repository.dart';
import 'package:parrokit/core/state/provider/mixins/clip_action_mixin.dart';
import 'package:parrokit/data/local/app_database.dart';

class _Clips implements ClipRepository {
  _Clips(this.db);
  final AppDatabase db;
  final failIds = <int>{};
  final deleted = <int>[];
  @override
  Future<bool> deleteClipById(int clipId) async {
    if (failIds.contains(clipId)) return false;
    deleted.add(clipId);
    await (db.delete(db.clips)..where((c) => c.id.equals(clipId))).go();
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Migration implements ClipMigrationRepository {
  Object? error;
  final calls = <String>[];
  Future<void> _go(String name) async {
    calls.add(name);
    if (error != null) throw error!;
  }

  @override
  Future<void> moveClipToServer(int clipId,
          {ClipMigrationProgressCallback? onProgress}) =>
      _go('server $clipId');
  @override
  Future<void> moveClipToGoogleDrive(int clipId,
          {ClipMigrationProgressCallback? onProgress}) =>
      _go('drive $clipId');
  @override
  Future<void> moveClipToLocal(int clipId,
          {ClipMigrationProgressCallback? onProgress}) =>
      _go('local $clipId');
  @override
  Future<bool> clearRemoteClipCache(int clipId) async {
    await _go('clear $clipId');
    return true;
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Coordinator implements LibraryEntitySyncCoordinator {
  final deleted = <int>[];
  @override
  Future<void> deleteCollection(int id) async => deleted.add(id);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Host extends ChangeNotifier with ClipActionMixin {
  _Host(this.db, this.service, this.migrationService,
      this.libraryEntitySyncCoordinator);
  @override
  final AppDatabase db;
  @override
  final ClipRepository service;
  @override
  final ClipMigrationRepository migrationService;
  @override
  final LibraryEntitySyncCoordinator libraryEntitySyncCoordinator;

  @override
  int? selectedGroupId = 7;
  @override
  int? selectedCollectionId;
  final calls = <String>[];

  @override
  Future<void> selectGroup(int? id) async => calls.add('group $id');
  @override
  Future<void> selectCollection(int? id) async => calls.add('collection $id');
  @override
  Future<void> loadGroups() async => calls.add('loadGroups');
  @override
  Future<void> loadCollections() async => calls.add('loadCollections');
  @override
  Future<void> refreshStorageUsage() async => calls.add('usage');
}

void main() {
  late AppDatabase db;
  late _Clips clips;
  late _Migration migration;
  late _Coordinator coordinator;
  late _Host host;

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    clips = _Clips(db);
    migration = _Migration();
    coordinator = _Coordinator();
    host = _Host(db, clips, migration, coordinator);
  });

  tearDown(() => db.close());

  Future<int> collection(String name) async =>
      (await db.collectionsDao.findOrCreate(name, 'local')).id;
  Future<int> clipIn(int? col) =>
      db.into(db.clips).insert(ClipsCompanion.insert(
          title: 'c', filePath: '', durationMs: 1, collectionId: Value(col)));

  group('클립 지우고 다시 부르기', () {
    test('못 지우면 false, 아무 화면도 다시 안 부른다', () async {
      final id = await clipIn(null);
      clips.failIds.add(id);
      expect(await host.deleteClipById(id), isFalse);
      expect(host.calls, isEmpty);
    });

    test('가상 \'모든 클립\' 보기면 그 보기를 다시', () async {
      host.selectedCollectionId = -1;
      expect(await host.deleteClipById(await clipIn(null)), isTrue);
      expect(host.calls, ['collection -1']);
    });

    // 두 갈래 모두 지웠으면 true다(정리 잡 반복 795, 참·거짓 뒤집기). 예전엔
    // 다시 부른 화면만 봐서 `return true`를 `false`로 바꿔도 통과했다 - 그러면
    // 지우고도 '지우지 못했어요'가 뜬다(클립 목록이 이 값으로 알린다).
    test('보던 콜렉션이 남아 있으면 그 콜렉션을, 사라졌으면 그룹을', () async {
      final col = await collection('A');
      host.selectedCollectionId = col;
      await clipIn(col);
      expect(await host.deleteClipById(await clipIn(col)), isTrue);
      expect(host.calls, ['collection $col']);

      host.calls.clear();
      host.selectedCollectionId = 999;
      expect(await host.deleteClipById(await clipIn(null)), isTrue);
      expect(host.calls, ['group 7']);
    });
  });

  group('콜렉션 지우기', () {
    test('안의 클립을 하나씩 지우고, 원격·그룹 연결·콜렉션을 지운 뒤 그룹을 다시', () async {
      final col = await collection('A');
      final a = await clipIn(col);
      final b = await clipIn(col);
      final group =
          await db.into(db.groups).insert(GroupsCompanion.insert(name: 'G'));
      await db.into(db.groupCollections).insert(
          GroupCollectionsCompanion.insert(groupId: group, collectionId: col));

      expect(await host.deleteCollectionById(col), isTrue);
      expect(clips.deleted, [a, b]);
      expect(coordinator.deleted, [col]);
      expect(await db.select(db.groupCollections).get(), isEmpty);
      expect(await db.collectionsDao.findById(col), isNull);
      expect(host.calls, ['group 7']);
    });

    // 다른 콜렉션은 건드리지 않는다(정리 잡 반복 918). 위 테스트는 콜렉션이 하나뿐이라
    // 세 질의의 거르기(`..where(...)`)를 통째로 빼도 통과했다 - 그러면 **폴더 하나를
    // 지우는데 모든 클립·모든 그룹 연결·모든 폴더가 지워진다.**
    test('지우는 콜렉션의 클립·연결·콜렉션만 지우고 다른 콜렉션은 그대로', () async {
      final col = await collection('A');
      final keep = await collection('B');
      final a = await clipIn(col);
      final b = await clipIn(keep);
      final group =
          await db.into(db.groups).insert(GroupsCompanion.insert(name: 'G'));
      for (final c in [col, keep]) {
        await db.into(db.groupCollections).insert(
            GroupCollectionsCompanion.insert(groupId: group, collectionId: c));
      }

      expect(await host.deleteCollectionById(col), isTrue);
      expect(clips.deleted, [a]);
      expect(clips.deleted, isNot(contains(b)));
      expect([
        for (final gc in await db.select(db.groupCollections).get())
          gc.collectionId
      ], [
        keep
      ]);
      expect(await db.collectionsDao.findById(col), isNull);
      expect(await db.collectionsDao.findById(keep), isNotNull);
    });

    // 결함 후보(반복 217, 사용자 몫): 클립 하나를 못 지워도(원격 실패 등) 결과를 안 보고
    // **원격 콜렉션을 먼저 지운다.** 그 뒤 기기 콜렉션을 지우려다 남은 클립의 FK에 걸려
    // 던진다 - 원격 콜렉션은 이미 없고 기기 콜렉션은 남는다.
    test('지금 동작: 클립 하나를 못 지워도 원격 콜렉션을 지우고, 기기 쪽에서 던진다', () async {
      final col = await collection('A');
      final stuck = await clipIn(col);
      clips.failIds.add(stuck);
      Object? error;
      try {
        await host.deleteCollectionById(col);
      } catch (e) {
        error = e;
      }
      expect(coordinator.deleted, [col], reason: '원격 콜렉션은 이미 지웠다');
      expect(error, isNotNull, reason: '남은 클립이 콜렉션을 붙잡고 있다');
      expect(await db.collectionsDao.findById(col), isNotNull);
    });
  });

  group('옮기기·캐시 비우기', () {
    test('성공하면 true, 용량을 다시 세고 알린다', () async {
      var notified = 0;
      host.addListener(() => notified++);
      expect(await host.moveClipToServer(1), isTrue);
      expect(await host.moveClipToGoogleDrive(2), isTrue);
      expect(await host.moveClipToLocal(3), isTrue);
      expect(await host.clearRemoteClipCache(4), isTrue);
      expect(migration.calls, ['server 1', 'drive 2', 'local 3', 'clear 4']);
      expect(host.calls.where((c) => c == 'usage'), hasLength(4));
      expect(notified, 4);
    });

    test('실패하면 던지지 않고 false, 용량도 안 센다', () async {
      migration.error = StateError('no');
      expect(await host.moveClipToServer(1), isFalse);
      expect(await host.moveClipToGoogleDrive(1), isFalse);
      expect(await host.moveClipToLocal(1), isFalse);
      expect(await host.clearRemoteClipCache(1), isFalse);
      expect(host.calls, isEmpty);
    });
  });
}
