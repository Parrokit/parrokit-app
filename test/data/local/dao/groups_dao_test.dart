// 보관함 그룹 DB 길(정리 잡 반복 434).
//
// 기기·서버 그룹을 저장 방식별로 담고, 동기화(library_entity_sync_coordinator)가
// 원격 id·이름으로 찾아 이름을 고치고 원격 id를 적는다. 여덟 길 중 일곱이
// 직접 묶이지 않았다. 찾기가 저장 방식을 안 가르면 기기 그룹과 서버 그룹이
// 한 줄로 합쳐진다.
//
// 실행: flutter test test/data/local/groups_dao_test.dart
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/data/local/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.withExecutor(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('목록은 그 저장 방식의 것만, 이름 차례로', () async {
    final dao = db.groupsDao;
    await dao.insertGroup('여행', 'local');
    await dao.insertGroup('가사', 'local');
    await dao.insertGroup('서버 것', 'server');

    expect((await dao.getAllGroups('local')).map((g) => g.name), ['가사', '여행']);
    expect((await dao.getAllGroups('server')).map((g) => g.name), ['서버 것']);
    expect(await dao.getAllGroups('gdrive'), isEmpty);
  });

  test('만들면 원격 id까지 담고 id로 찾는다', () async {
    final dao = db.groupsDao;
    final id = await dao.insertGroup('여행', 'server', remoteId: 'r1');
    final found = await dao.findById(id);
    expect(found?.name, '여행');
    expect(found?.storageMode, 'server');
    expect(found?.remoteId, 'r1');
    expect(await dao.findById(id + 99), isNull);
  });

  test('원격 id로 찾는다', () async {
    final dao = db.groupsDao;
    await dao.insertGroup('여행', 'server', remoteId: 'r1');
    await dao.insertGroup('가사', 'server', remoteId: 'r2');
    expect((await dao.findByRemoteId('r2'))?.name, '가사');
    expect(await dao.findByRemoteId('없음'), isNull);
  });

  test('이름으로 찾을 때 저장 방식을 가른다', () async {
    final dao = db.groupsDao;
    final local = await dao.insertGroup('여행', 'local');
    final server = await dao.insertGroup('여행', 'server');

    expect((await dao.findByNameAndStorageMode('여행', 'local'))?.id, local);
    expect((await dao.findByNameAndStorageMode('여행', 'server'))?.id, server);
    expect(await dao.findByNameAndStorageMode('여행', 'gdrive'), isNull);
  });

  test('이름과 원격 id를 고치면 그 줄만 바뀐다(원격 id는 비울 수도)', () async {
    final dao = db.groupsDao;
    final a = await dao.insertGroup('여행', 'server', remoteId: 'r1');
    final b = await dao.insertGroup('가사', 'server', remoteId: 'r2');

    await dao.updateName(a, '여행 2');
    await dao.updateRemoteId(a, null);

    final changed = await dao.findById(a);
    expect(changed?.name, '여행 2');
    expect(changed?.remoteId, isNull);
    final other = await dao.findById(b);
    expect(other?.name, '가사');
    expect(other?.remoteId, 'r2');
  });

  test('지우면 그 줄만 사라진다', () async {
    final dao = db.groupsDao;
    final a = await dao.insertGroup('여행', 'local');
    final b = await dao.insertGroup('가사', 'local');
    await dao.deleteGroupById(a);
    expect(await dao.findById(a), isNull);
    expect(await dao.findById(b), isNotNull);
  });

  // 같은 것이 둘이어도 하나를 돌려준다(정리 잡 반복 937). 찾기 둘이 `..limit(1)` 뒤
  // `getSingleOrNull()`인데, 테스트는 다 하나씩이라 `limit`을 빼도 통과했다. 이름·저장
  // 방식이 같은 줄은 실제로 둘 생긴다(서버 id가 다른 같은 이름은 정리가 따로 만든다) -
  // 빠지면 **그다음 동기화에서 이름으로 찾다가 오류가 나 당겨 오기가 멈춘다.**
  test('이름·저장 방식이나 원격 id가 같은 줄이 둘이어도 하나를 돌려준다', () async {
    for (var i = 0; i < 2; i++) {
      await db.into(db.groups).insert(GroupsCompanion.insert(
          name: '같음', storageMode: const Value('server'), remoteId: const Value('r1')));
    }
    expect(await db.groupsDao.findByNameAndStorageMode('같음', 'server'), isNotNull);
    expect(await db.groupsDao.findByRemoteId('r1'), isNotNull);
  });
}
