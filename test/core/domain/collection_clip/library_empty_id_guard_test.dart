// 보관함 원격 문서를 쓰고 지우는 자리의 빈 id 막기(정리 잡 반복 643).
//
// `uid.isEmpty || docId.isEmpty`처럼 둘 중 하나만 비어도 그만두는 자리가 셋인데,
// 테스트는 둘 다 찬 값만 줘서 `||`를 `&&`로 바꿔도 통과했다. 그러면 로그인이
// 풀린 채(uid '') 부른 지우기가 `users//…` 아래를 건드리고, id 없는 폴더를
// 쓰기가 빈 이름 문서를 만든다(진짜 Firestore는 빈 경로에서 던진다).
// 폴더 이름 바꾸기 계산도 새 이름이 빈 때를 안 봐서 같은 꼴로 살아남았다.
//
// 실행: flutter test test/core/domain/collection_clip/library_empty_id_guard_test.dart
import 'package:drift/native.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/clip_firestore_metadata_datasource.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/library_entity_remote_sync_datasource.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/library_entity_sync_coordinator.dart';
import 'package:parrokit/core/infrastructure/services/cloud/google_drive_storage_service.dart';
import 'package:parrokit/data/local/app_database.dart';

void main() {
  late AppDatabase db;
  late FakeFirebaseFirestore firestore;
  late ClipFirestoreMetadataDatasource meta;
  late LibraryEntityRemoteSyncDatasource entities;

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    firestore = FakeFirebaseFirestore();
    meta = ClipFirestoreMetadataDatasource(db, firestore: firestore);
    entities =
        LibraryEntityRemoteSyncDatasource(meta, GoogleDriveStorageService());
  });

  tearDown(() => db.close());

  Future<List<String>> idsIn(String uid, String kind) async => [
        for (final d in (await meta.libraryCollectionRef(uid, kind).get()).docs)
          d.id
      ];

  test('클립 문서 지우기: uid나 문서 id 하나만 비어도 아무것도 안 지운다', () async {
    for (final uid in ['u1', '']) {
      for (final id in ['doc1', '']) {
        await meta.libraryClipDocRef(uid, id).set({'title': '$uid/$id'});
      }
    }
    await meta.deleteLibraryClipDoc('', 'doc1');
    await meta.deleteLibraryClipDoc('u1', '');
    expect(await idsIn('u1', 'clips'), unorderedEquals(['doc1', '']));
    expect(await idsIn('', 'clips'), unorderedEquals(['doc1', '']));
  });

  test('폴더·그룹 문서 쓰기: uid나 원격 id 하나만 비어도 아무것도 안 쓴다', () async {
    await entities.upsertServerEntity(
        uid: '', kind: 'collections', remoteId: 'r1', fields: {'name': 'a'});
    await entities.upsertServerEntity(
        uid: 'u1', kind: 'collections', remoteId: '', fields: {'name': 'a'});
    expect(await idsIn('', 'collections'), isEmpty);
    expect(await idsIn('u1', 'collections'), isEmpty);
  });

  test('폴더·그룹 문서 지우기: uid나 원격 id 하나만 비어도 아무것도 안 지운다', () async {
    for (final uid in ['u1', '']) {
      for (final id in ['r1', '']) {
        await meta.libraryCollectionRef(uid, 'collections').doc(id).set({});
      }
    }
    await entities.deleteServerEntity(
        uid: '', kind: 'collections', remoteId: 'r1');
    await entities.deleteServerEntity(
        uid: 'u1', kind: 'collections', remoteId: '');
    expect(await idsIn('u1', 'collections'), unorderedEquals(['r1', '']));
    expect(await idsIn('', 'collections'), unorderedEquals(['r1', '']));
  });

  test('폴더 이름 바꾸기 계산: 옛 경로나 새 경로가 비면 옮기지 않는다', () {
    expect(LibraryEntitySyncCoordinator.renamedFolderPath('여행/일본', '여행', ''),
        isNull);
    expect(
        LibraryEntitySyncCoordinator.renamedFolderPath('여행/일본', ' / ', '여행2'),
        isNull);
  });
}
