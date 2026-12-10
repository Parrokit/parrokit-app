// 보관함 구조(그룹·폴더) 서버 당겨 오기·정리·그룹 지우기(정리 잡 반복 265).
//
// `library_entity_sync_coordinator.dart`의 몇 갈래가 돌지 않았다: 서버에서 지워진 **그룹**
// 정리, 다른 기기에서 바꾼 **그룹 이름** 따르기, 이름 같은 기기 그룹 입양, 그룹 지우기의 서버
// 문서 지우기. 틀리면 지운 그룹이 다시 살아나거나, 같은 그룹이 둘이 된다.
//
// 가짜 Firestore 위의 진짜 원격 동기화로 돈다. 서버 자리:
// `users/u1/namespaces/library/{groups|collections}/{remoteId}`.
//
// 실행: flutter test test/core/domain/collection_clip/library_structure_reconcile_test.dart
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/clip_firestore_metadata_datasource.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/library_entity_remote_sync_datasource.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/library_entity_sync_coordinator.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/remote_doc_id_resolver.dart';
import 'package:parrokit/core/infrastructure/services/cloud/google_drive_storage_service.dart';
import 'package:parrokit/data/local/app_database.dart';

const _server = 'server';

void main() {
  late AppDatabase db;
  late FakeFirebaseFirestore fs;
  late LibraryEntitySyncCoordinator coordinator;

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    fs = FakeFirebaseFirestore();
    coordinator = LibraryEntitySyncCoordinator(
      db,
      LibraryEntityRemoteSyncDatasource(
          ClipFirestoreMetadataDatasource(db, firestore: fs),
          GoogleDriveStorageService()),
      RemoteDocIdResolver(),
      currentUid: () => 'u1',
    );
  });
  tearDown(() => db.close());

  String path(String kind) => 'users/u1/namespaces/library/$kind';
  Future<void> remote(String kind, String id, Map<String, dynamic> data) =>
      fs.collection(path(kind)).doc(id).set(data);

  Future<int> addGroup(String name,
          {String? remoteId, String mode = _server}) =>
      db.into(db.groups).insert(GroupsCompanion.insert(
          name: name, storageMode: Value(mode), remoteId: Value(remoteId)));
  Future<int> folder(String name, {String? remoteId, String mode = _server}) =>
      db.into(db.collections).insert(CollectionsCompanion.insert(
          name: name, storageMode: Value(mode), remoteId: Value(remoteId)));
  Future<void> link(int groupId, int folderId) =>
      db.into(db.groupCollections).insert(GroupCollectionsCompanion.insert(
          groupId: groupId, collectionId: folderId));

  Future<Set<String>> groupNames() async =>
      {for (final g in await db.select(db.groups).get()) g.name};
  Future<Set<String>> folderNames() async =>
      {for (final c in await db.select(db.collections).get()) c.name};

  group('정리(서버가 기준)', () {
    test('서버에서 지워진 그룹은 비었으면 지우고, 폴더가 남았으면 둔다', () async {
      await remote('groups', 'g-keep', {'name': '남음'});
      await addGroup('남음', remoteId: 'g-keep');
      await addGroup('사라짐', remoteId: 'g-gone');
      final busy = await addGroup('아직 폴더 있음', remoteId: 'g-busy');
      final f = await folder('폴더', remoteId: 'c-keep');
      await remote('collections', 'c-keep', {'name': '폴더'});
      await link(busy, f);
      await addGroup('안 올린 그룹'); // remoteId 없음
      await addGroup('기기 그룹', remoteId: 'g-local', mode: 'local');

      final removed = await coordinator.reconcileServerAfterClips('u1');

      expect(removed, 1);
      expect(await groupNames(), {'남음', '아직 폴더 있음', '안 올린 그룹', '기기 그룹'});
    });

    test('폴더가 지워지면 그 그룹 연결도 지워지고, 빈 그룹은 같은 번에 지워진다', () async {
      final g = await addGroup('묶음', remoteId: 'g-gone');
      final f = await folder('폴더', remoteId: 'c-gone');
      await link(g, f);

      expect(await coordinator.reconcileServerAfterClips('u1'), 2);
      expect(await folderNames(), isEmpty);
      expect(await groupNames(), isEmpty);
      expect(await db.select(db.groupCollections).get(), isEmpty);
    });

    // 사라진 그 폴더만 본다(정리 잡 반복 926). 위 테스트들은 폴더가 하나뿐이라 '클립이
    // 남았나'와 연결 지우기의 `..where(collectionId)`를 빼도 통과했다 - 빠지면 **다른
    // 폴더에 클립이 있다는 까닭으로 사라진 빈 폴더를 못 치우고**, 치울 때 **남는 폴더의
    // 그룹 연결까지** 지운다.
    test('사라진 빈 폴더만 치우고, 남는 폴더의 클립·연결은 그 판단에 끼지 않는다', () async {
      await remote('groups', 'g-keep', {'name': '묶음'});
      final g = await addGroup('묶음', remoteId: 'g-keep');
      await remote('collections', 'c-keep', {'name': '남는 폴더'});
      final keep = await folder('남는 폴더', remoteId: 'c-keep');
      await db.into(db.clips).insert(ClipsCompanion.insert(
          title: 'c', filePath: '', durationMs: 1, collectionId: Value(keep)));
      final gone = await folder('사라진 폴더', remoteId: 'c-gone');
      await link(g, keep);
      await link(g, gone);

      expect(await coordinator.reconcileServerAfterClips('u1'), 1);
      expect(await folderNames(), {'남는 폴더'});
      expect(
          [for (final gc in await db.select(db.groupCollections).get()) gc.collectionId],
          [keep]);
    });

    // 서버 정리는 서버 폴더만 본다(정리 잡 반복 928). 폴더 고르기(`storageMode == server &
    // remoteId != null`)를 통째로 빼도 통과했다 - 빠지면 **서버를 맞출 때 서버 목록에 없는
    // 빈 Drive 폴더까지 지운다.**
    test('서버를 맞춰도 빈 Drive 폴더는 지우지 않는다', () async {
      await folder('드라이브 폴더', remoteId: 'drive-1', mode: 'gdrive');
      expect(await coordinator.reconcileServerAfterClips('u1'), 0);
      expect(await folderNames(), {'드라이브 폴더'});
    });

    test('클립이 남은 폴더는 서버에서 지워져도 둔다', () async {
      final f = await folder('클립 있음', remoteId: 'c-gone');
      await db.into(db.clips).insert(ClipsCompanion.insert(
          title: 'c', filePath: '', durationMs: 1, collectionId: Value(f)));
      expect(await coordinator.reconcileServerAfterClips('u1'), 0);
      expect(await folderNames(), {'클립 있음'});
    });

    // 둘 이상이어도 둔다(정리 잡 반복 937). '아직 있나'를 `..limit(1)` 뒤
    // `getSingleOrNull()`로 묻는데, 위 테스트들은 클립·폴더가 하나뿐이라 `limit`을 빼도
    // 통과했다 - 빠지면 **둘 이상일 때 `getSingleOrNull`이 터져 정리가 통째로 멈춘다.**
    test('클립이 둘 남은 폴더, 폴더가 둘 남은 그룹도 서버에서 지워져도 둔다', () async {
      final f = await folder('클립 둘', remoteId: 'c-gone');
      for (final t in ['a', 'b']) {
        await db.into(db.clips).insert(ClipsCompanion.insert(
            title: t, filePath: '', durationMs: 1, collectionId: Value(f)));
      }
      final g = await addGroup('폴더 둘', remoteId: 'g-gone');
      for (final name in ['하나', '둘']) {
        final kept = await folder(name, remoteId: 'c-$name');
        await remote('collections', 'c-$name', {'name': name});
        await link(g, kept);
      }

      expect(await coordinator.reconcileServerAfterClips('u1'), 0);
      expect(await folderNames(), {'클립 둘', '하나', '둘'});
      expect(await groupNames(), {'폴더 둘'});
    });
  });

  group('당겨 오기', () {
    test('다른 기기에서 바꾼 그룹 이름을 따른다(새로 세지 않음)', () async {
      await addGroup('옛 이름', remoteId: 'g1');
      await remote('groups', 'g1', {'name': ' 새 이름 '});
      expect(await coordinator.pullServer('u1'), 0);
      expect(await groupNames(), {'새 이름'});
    });

    test('이름 같은 안 올린 그룹은 입양하고, 없으면 새로 만든다', () async {
      final mine = await addGroup('여행');
      await remote('groups', 'g1', {'name': '여행'});
      await remote('groups', 'g2', {'name': '음악'});
      await remote('groups', 'g3', {'name': '  '}); // 이름 없음은 건너뜀
      expect(await coordinator.pullServer('u1'), 1);
      final groups = await db.select(db.groups).get();
      expect(groups.firstWhere((g) => g.id == mine).remoteId, 'g1');
      expect(groups.map((g) => g.name).toSet(), {'여행', '음악'});
    });

    // 폴더도 그룹과 같다(정리 잡 반복 462). 이 기기에서 만들고 아직 안 올린
    // 같은 이름 폴더가 있으면 새로 만들지 않고 서버 id를 붙인다. 안 그러면
    // 같은 폴더가 둘이 된다. 이미 서버 id가 있는 같은 이름 폴더는 남의 것이다.
    test('이름 같은 안 올린 폴더는 입양하고, 서버 id가 있는 같은 이름은 따로 만든다', () async {
      final mine = await folder('여행');
      final other = await folder('음악', remoteId: 'c-other');
      await remote('collections', 'c1', {'name': '여행'});
      await remote('collections', 'c2', {'name': '음악'});
      await remote('collections', 'c-other', {'name': '음악'});

      expect(await coordinator.pullServer('u1'), 1, reason: '새로 만든 것은 c2뿐');
      final folders = await db.select(db.collections).get();
      expect(folders.firstWhere((c) => c.id == mine).remoteId, 'c1');
      expect(folders.firstWhere((c) => c.id == other).remoteId, 'c-other');
      expect(folders.where((c) => c.name == '여행'), hasLength(1));
      expect(
          folders.where((c) => c.name == '음악').map((c) => c.remoteId).toSet(),
          {'c-other', 'c2'});
    });

    test('안 올린 같은 이름 폴더라도 저장 방식이 다르면 입양하지 않는다', () async {
      final local = await folder('여행', mode: 'local');
      await remote('collections', 'c1', {'name': '여행'});

      expect(await coordinator.pullServer('u1'), 1);
      final folders = await db.select(db.collections).get();
      expect(folders.firstWhere((c) => c.id == local).remoteId, isNull);
      expect(
          folders.where((c) => c.remoteId == 'c1').single.storageMode, _server);
    });

    test('폴더를 서버가 적은 그룹에 잇는다(모르는 그룹은 건너뜀)', () async {
      await remote('groups', 'g1', {'name': '묶음'});
      await remote('collections', 'c1', {
        'name': '폴더',
        'groupRemoteIds': ['g1', 'g-unknown', 3],
      });
      expect(await coordinator.pullServer('u1'), 2);
      final links = await db.select(db.groupCollections).get();
      expect(links, hasLength(1));
      // 한 번 더 당겨도 연결이 둘이 되지 않는다.
      await coordinator.pullServer('u1');
      expect(await db.select(db.groupCollections).get(), hasLength(1));
    });
  });

  group('그룹 지우기', () {
    test('서버 그룹이면 서버 문서도 지운다', () async {
      await remote('groups', 'g1', {'name': '묶음'});
      final id = await addGroup('묶음', remoteId: 'g1');
      await coordinator.deleteGroup(id);
      expect((await fs.collection(path('groups')).doc('g1').get()).exists,
          isFalse);
    });

    test('안 올린 그룹이나 없는 그룹이면 서버를 건드리지 않는다', () async {
      await remote('groups', 'g1', {'name': '남의 것'});
      await coordinator.deleteGroup(await addGroup('기기만'));
      await coordinator.deleteGroup(999);
      expect((await fs.collection(path('groups')).get()).docs, hasLength(1));
    });
  });
}
