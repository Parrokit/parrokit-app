import 'package:cloud_firestore/cloud_firestore.dart';
// 그룹 안에 만든 서버 폴더가 다른 기기에서도 그 그룹 안에 들어오는지(반복 753).
//
// 커버리지(반복 743)에서 `_remoteIdsForGroups`가 안 돌았다. 폴더를 그룹과 함께
// 만들거나 이름을 바꿀 때, 그룹의 원격 id를 폴더 문서(`groupRemoteIds`)에 실어야
// 다른 기기가 받아서 같은 그룹에 넣는다. 안 실으면 다른 기기에서는 폴더가
// 그룹 밖으로 떨어진다.
//
// 실행: flutter test test/core/domain/collection_clip/collection_group_remote_test.dart
import 'package:drift/native.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/clip_firestore_metadata_datasource.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/library_entity_remote_sync_datasource.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/library_entity_sync_coordinator.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/remote_doc_id_resolver.dart';
import 'package:parrokit/core/infrastructure/services/cloud/google_drive_storage_service.dart';
import 'package:parrokit/data/local/app_database.dart';

void main() {
  const uid = 'u1';
  late FakeFirebaseFirestore firestore;
  late AppDatabase dbA;
  late AppDatabase dbB;
  late LibraryEntitySyncCoordinator a;
  late LibraryEntitySyncCoordinator b;

  LibraryEntitySyncCoordinator device(AppDatabase db) {
    final meta = ClipFirestoreMetadataDatasource(db, firestore: firestore);
    return LibraryEntitySyncCoordinator(
      db,
      LibraryEntityRemoteSyncDatasource(meta, GoogleDriveStorageService()),
      RemoteDocIdResolver(),
      currentUid: () => uid,
    );
  }

  setUp(() {
    firestore = FakeFirebaseFirestore();
    dbA = AppDatabase.withExecutor(NativeDatabase.memory());
    dbB = AppDatabase.withExecutor(NativeDatabase.memory());
    a = device(dbA);
    b = device(dbB);
  });

  tearDown(() async {
    await dbA.close();
    await dbB.close();
  });

  /// [db]에서 이름이 [collection]인 폴더가 든 그룹 이름들.
  Future<List<String>> groupsOf(AppDatabase db, String collection) async {
    final c = await (db.select(db.collections)
          ..where((t) => t.name.equals(collection)))
        .getSingle();
    final links = await (db.select(db.groupCollections)
          ..where((t) => t.collectionId.equals(c.id)))
        .get();
    return [
      for (final l in links)
        (await (db.select(db.groups)..where((g) => g.id.equals(l.groupId)))
                .getSingle())
            .name,
    ];
  }

  test('그룹 안에 만든 서버 폴더는 다른 기기에서도 그 그룹 안에 들어온다', () async {
    final group = await a.createGroup('영어', 'server');
    await a.createCollection('여행', 'server', groupIds: [group.id]);

    await b.pullServer(uid);
    expect(await groupsOf(dbB, '여행'), ['영어']);
  });

  test('이름을 바꿔도 그룹은 그대로 따라간다', () async {
    final group = await a.createGroup('영어', 'server');
    final trip = await a.createCollection('여행', 'server', groupIds: [group.id]);
    await a.renameCollection(trip.id, '해외여행');

    await b.pullServer(uid);
    expect(await groupsOf(dbB, '해외여행'), ['영어']);
  });

  // 서버 폴더·그룹 이름의 앞뒤 빈칸(정리 잡 반복 873). 위 테스트는 이 앱이 만든
  // 깨끗한 이름만 받아서, 받을 때의 `.trim()`을 빼도 통과했다 - 그러면 빈칸 붙은
  // 이름이 그대로 폴더가 되어 같은 이름 폴더와 따로 놀고, 빈칸뿐인 이름은 빈 폴더가 된다.
  test('받을 때 폴더·그룹 이름 앞뒤 빈칸을 떼고, 빈칸뿐인 것은 건너뛴다', () async {
    await a.createGroup('영어', 'server');
    await a.createCollection('여행', 'server');
    final meta = ClipFirestoreMetadataDatasource(dbA, firestore: firestore);
    CollectionReference<Map<String, dynamic>> ref(String kind) =>
        meta.libraryCollectionRef(uid, kind);
    Future<void> respace(String kind) async {
      final docs = (await ref(kind).get()).docs;
      final doc = docs.single;
      await doc.reference.update({'name': '  ${doc.data()['name']}  '});
      await ref(kind).doc('blank').set({...doc.data(), 'name': '   '});
    }

    await respace('groups');
    await respace('collections');
    await b.pullServer(uid);

    expect([for (final c in await dbB.select(dbB.collections).get()) c.name],
        ['여행']);
    expect(
        [for (final g in await dbB.select(dbB.groups).get()) g.name], ['영어']);
  });
}
