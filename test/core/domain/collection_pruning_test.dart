// 빈 콜렉션을 치우는 일이 **한 곳**에 있다(정리 잡 반복 102).
//
// 전에는 이 여덟 줄이 세 파일에 똑같이 적혀 있었다(`clip_repository_impl`,
// `clip_migration_repository_impl`, `clip_remote_library_sync_datasource`).
// 부르는 자리는 일곱 군데. **콜렉션을 지우는 코드라 한 곳만 달라지면, 클립을
// 어떤 길로 옮겼는지에 따라 빈 콜렉션이 남거나 원격만 지워진다.**
//
// 실행: flutter test test/core/domain/collection_pruning_test.dart
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/library_entity_sync_coordinator.dart';
import 'package:parrokit/core/domain/collection_clip/data/utils/collection_pruning.dart';
import 'package:parrokit/data/local/app_database.dart';

/// 원격을 부르지 않고 **불렸는지만** 센다.
class _CountingCoordinator implements LibraryEntitySyncCoordinator {
  final List<int> deleted = [];

  @override
  Future<void> deleteCollection(int id) async => deleted.add(id);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('${invocation.memberName}은 쓰지 않는다');
}

void main() {
  late AppDatabase db;
  late _CountingCoordinator coordinator;

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    coordinator = _CountingCoordinator();
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> prune(int collectionId) => pruneCollectionIfEmpty(
        db: db,
        libraryEntitySyncCoordinator: coordinator,
        collectionId: collectionId,
      );

  test('비었으면 원격과 로컬 둘 다 치운다', () async {
    final collection = await db.collectionsDao.findOrCreate('여행', 'local');

    await prune(collection.id);

    expect(coordinator.deleted, [collection.id], reason: '원격을 안 치웠다');
    expect(await db.collectionsDao.fetchAll(), isEmpty, reason: '로컬이 남았다');
  });

  // 이 검사가 없으면 클립이 남은 콜렉션을 원격에서 지운다.
  test('클립이 남아 있으면 아무것도 하지 않는다', () async {
    final collection = await db.collectionsDao.findOrCreate('여행', 'local');
    await db.into(db.clips).insert(ClipsCompanion.insert(
        title: 'c',
        filePath: '',
        durationMs: 1000,
        collectionId: Value(collection.id)));

    await prune(collection.id);

    expect(coordinator.deleted, isEmpty, reason: '원격을 지웠다');
    expect((await db.collectionsDao.fetchAll()).map((c) => c.name), ['여행']);
  });

  // 다른 콜렉션의 클립은 세지 않는다. 세면 멀쩡한 콜렉션이 안 치워진다.
  test('다른 콜렉션의 클립은 세지 않는다', () async {
    final mine = await db.collectionsDao.findOrCreate('여행', 'local');
    final other = await db.collectionsDao.findOrCreate('공부', 'local');
    await db.into(db.clips).insert(ClipsCompanion.insert(
        title: 'c',
        filePath: '',
        durationMs: 1000,
        collectionId: Value(other.id)));

    await prune(mine.id);

    expect(coordinator.deleted, [mine.id]);
    expect((await db.collectionsDao.fetchAll()).map((c) => c.name), ['공부']);
  });

  // 원격을 먼저 치운다. 로컬을 먼저 지우면 deleteCollection이 콜렉션을 못
  // 찾아(findById가 null) 원격 기록이 그대로 남는다.
  test('원격을 로컬보다 먼저 치운다', () async {
    final collection = await db.collectionsDao.findOrCreate('여행', 'local');
    List<Collection>? seenWhileDeleting;
    final watching = _OrderCoordinator(() async {
      seenWhileDeleting = await db.collectionsDao.fetchAll();
    });

    await pruneCollectionIfEmpty(
      db: db,
      libraryEntitySyncCoordinator: watching,
      collectionId: collection.id,
    );

    expect(seenWhileDeleting, isNotNull, reason: '원격을 아예 안 불렀다');
    expect(seenWhileDeleting!.map((c) => c.name), ['여행'],
        reason: '로컬을 먼저 지웠다');
  });

  group('손으로 적어 둔 곳이 없다', () {
    String code(String path) => File(path)
        .readAsLinesSync()
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');

    // 자리를 이름으로 적어 두면 목록 밖에 거리가 남아도 통과한다
    // (반복 101에서 배웠다). lib 전체를 본다.
    test('치우는 일이 lib 전체에 한 곳뿐이다', () {
      final owners = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) {
            final source = code(file.path);
            return source.contains('libraryEntitySyncCoordinator.deleteCollection(') &&
                source.contains('collectionsDao.pruneIfEmpty(');
          })
          .map((file) => file.path)
          .toList();
      expect(owners, [
        'lib/core/domain/collection_clip/data/utils/collection_pruning.dart',
      ]);
    });

    // 세 파일은 부르기만 한다. 다시 적어 두면 위 테스트가 잡지만, 세 자리가
    // 공용 함수를 쓰는 것도 못 박아 둔다.
    test('세 파일은 공용 함수를 부른다', () {
      for (final path in [
        'lib/core/domain/collection_clip/data/repositories/clip_repository_impl.dart',
        'lib/core/domain/collection_clip/data/repositories/clip_migration_repository_impl.dart',
        'lib/core/domain/collection_clip/data/datasources/clip_remote_library_sync_datasource.dart',
      ]) {
        expect(code(path), contains('pruneCollectionIfEmpty('), reason: path);
      }
    });
  });

  // 옮기기 셋(서버·드라이브·기기)이 '옛 콜렉션이 있고 새 것과 다르면 치운다'
  // 세 줄을 따로 적었다. 한 곳에 모았다(정리 잡 반복 312).
  test('옮기기 셋은 빠져나온 콜렉션 치우기를 한 곳에 맡긴다', () {
    final code = File(
            'lib/core/domain/collection_clip/data/repositories/clip_migration_repository_impl.dart')
        .readAsLinesSync()
        .where((l) => !l.trimLeft().startsWith('//'))
        .join('\n');
    expect(
        'await _pruneLeftCollection(oldCollectionId, newCollectionId);'
            .allMatches(code)
            .length,
        3);
    expect('oldCollectionId != newCollectionId'.allMatches(code).length, 1);
    expect('_pruneCollectionIfEmpty('.allMatches(code).length, 2,
        reason: '선언 하나와 그 함수 안의 부름 하나');
  });
}

/// 원격을 치우는 동안 로컬이 어떤 상태인지 들여다본다.
class _OrderCoordinator implements LibraryEntitySyncCoordinator {
  _OrderCoordinator(this.onDelete);

  final Future<void> Function() onDelete;

  @override
  Future<void> deleteCollection(int id) => onDelete();

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('${invocation.memberName}은 쓰지 않는다');
}
