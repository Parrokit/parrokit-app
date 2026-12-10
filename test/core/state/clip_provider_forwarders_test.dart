// 보관함 홈·클립 목록이 부르는 ClipProvider 길 둘(반복 746).
//
// 커버리지(반복 743)에서 안 돌던 `clip_provider`의 18줄 가운데 앱이 실제로
// 부르는 것: 보관함 홈의 저장위치별 클립 읽기(`fetchClipItemsByStorageMode`)와
// 클립 목록의 컬렉션 다시 읽기(`loadCollections`). 나머지(`countClipsInCollection`·
// `fetchAllCollections`·`isClipSelected`·`refreshServerStorageUsage`)는 쓰는 곳이
// 없어 `route_reachability_test`의 목록에 이미 올라 있다.
//
// 실행: flutter test test/core/state/clip_provider_forwarders_test.dart
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/constants/clip_storage_constants.dart';
import 'package:parrokit/core/infrastructure/services/cloud/google_drive_storage_service.dart';
import 'package:parrokit/core/state/provider/clip_provider.dart';
import 'package:parrokit/data/local/app_database.dart';

const _local = ClipStorageConstants.storageModeLocal;
const _server = ClipStorageConstants.storageModeServer;

class _Drive extends GoogleDriveStorageService {
  @override
  Future<String?> currentAccountKey() async => null;
  @override
  Future<bool> hasConnectedAccount() async => false;
  @override
  Future<GoogleDriveStorageQuota?> fetchStorageQuota() async => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late ClipProvider p;

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    p = ClipProvider(db,
        currentUid: () => null, googleDriveStorageService: _Drive());
  });

  tearDown(() async {
    await pumpEventQueue();
    p.dispose();
    await db.close();
  });

  Future<int> addClip(String title, String mode) =>
      db.into(db.clips).insert(ClipsCompanion.insert(
            title: title,
            filePath: '/f/$title.mp4',
            durationMs: 1000,
            storageMode: Value(mode),
          ));

  Future<int> addCollection(String name, String mode) =>
      db.into(db.collections).insert(
          CollectionsCompanion.insert(name: name, storageMode: Value(mode)));

  test('저장위치별로 그 자리의 클립만 읽는다', () async {
    await addClip('기기 하나', _local);
    await addClip('기기 둘', _local);
    await addClip('서버 하나', _server);

    final local = await p.fetchClipItemsByStorageMode(_local);
    expect({for (final i in local) i.clip.title}, {'기기 하나', '기기 둘'});
  });

  test('컬렉션을 다시 읽으면 지금 저장위치 것만 담고 알린다', () async {
    await addCollection('기기 모음', _local);
    await addCollection('서버 모음', _server);
    await p.setActiveStorageMode(_local);
    var notified = 0;
    p.addListener(() => notified++);

    await p.loadCollections();

    expect([for (final c in p.collections) c.name], ['기기 모음']);
    expect(notified, greaterThan(0));
  });
}
