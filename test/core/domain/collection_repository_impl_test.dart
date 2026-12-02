// 콜렉션 목록 저장소가 그룹 id 세 가지 뜻을 가르는지(정리 잡 반복 295).
//
// null은 '어느 그룹에도 없는 콜렉션', allGroupsId(-1)는 '모든 폴더', 그
// 밖은 '그 그룹 안'이다. 전에는 -1을 저장소·ClipProvider·폴더 화면 아홉
// 자리에 손으로 적었다. 이 파일은 테스트가 없었다.
//
// 실행: flutter test test/core/domain/collection_repository_impl_test.dart
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/repositories/collection_repository_impl.dart';
import 'package:parrokit/core/domain/collection_clip/domain/repositories/collection_repository.dart';
import 'package:parrokit/data/local/app_database.dart';

void main() {
  late AppDatabase db;
  late CollectionRepositoryImpl repo;
  late int travel;
  late int work;

  setUp(() async {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    repo = CollectionRepositoryImpl(db);
    travel = await db.into(db.groups).insert(GroupsCompanion.insert(name: '여행'));
    work = await db.into(db.groups).insert(GroupsCompanion.insert(name: '일'));
  });
  tearDown(() => db.close());

  Future<int> collection(String name, {String mode = 'local', int? group}) async {
    final id = await db.into(db.collections).insert(
        CollectionsCompanion.insert(name: name, storageMode: Value(mode)));
    if (group != null) {
      await db.into(db.groupCollections).insert(
          GroupCollectionsCompanion.insert(groupId: group, collectionId: id));
    }
    return id;
  }

  Future<List<String>> names(int? groupId, [String mode = 'local']) async =>
      (await repo.getVisibleCollectionsForGroup(groupId, mode))
          .map((c) => c.name)
          .toList();

  test('모든 폴더는 -1이다', () {
    expect(allGroupsId, -1);
  });

  group('그룹 id 세 가지', () {
    setUp(() async {
      await collection('파리', group: travel);
      await collection('도쿄', group: travel);
      await collection('회의', group: work);
      await collection('그냥');
      await collection('서버 것', mode: 'server', group: travel);
      await collection('서버 홀로', mode: 'server');
    });

    test('null은 그룹에 없는 것만', () async {
      expect(await names(null), ['그냥']);
      expect(await names(null, 'server'), ['서버 홀로']);
    });

    test('모든 폴더는 그 저장 방식 전부를 이름순으로', () async {
      expect(await names(allGroupsId), ['그냥', '도쿄', '파리', '회의']);
      expect(await names(allGroupsId, 'server'), ['서버 것', '서버 홀로']);
    });

    test('그룹 id면 그 그룹 안의 것만 이름순으로', () async {
      expect(await names(travel), ['도쿄', '파리']);
      expect(await names(work), ['회의']);
      expect(await names(travel, 'server'), ['서버 것']);
    });

    test('전부 보기도 저장 방식만 가른다', () async {
      final all = await repo.getAllVisibleCollections('local');
      expect(all.map((c) => c.name), ['그냥', '도쿄', '파리', '회의']);
    });
  });

  test('갓 만든 빈 콜렉션도 보인다', () async {
    // 클립 가시성을 거쳐 셈하던 예전 방식에서는 빈 콜렉션이 안 보였다.
    await collection('빈 것', group: travel);
    expect(await names(travel), ['빈 것']);
    expect(await names(allGroupsId), ['빈 것']);
  });

  test('모든 폴더를 -1로 손으로 적은 곳이 없다', () {
    const files = [
      'lib/core/domain/collection_clip/data/repositories/collection_repository_impl.dart',
      'lib/core/state/provider/clip_provider.dart',
      'lib/features/collection/library/presentation/sections/library_folder_section.dart',
    ];
    // 그룹 쪽 이름 바로 옆에 -1이 오는 꼴을 본다. 콜렉션 쪽(-1 = 모든 클립)은
    // 따로라 잡지 않는다.
    final pattern = RegExp(r'(GroupId|groupId|selectGroup\()\s*(==|!=|\()?\s*-1\b');
    for (final path in files) {
      final hits = File(path)
          .readAsLinesSync()
          .where((l) => !l.trimLeft().startsWith('//'))
          .where(pattern.hasMatch)
          .toList();
      expect(hits, isEmpty, reason: path);
    }
    final provider = File(files[1]).readAsStringSync();
    // selectGroup 하나와 뒤에서 다시 읽는 _refreshCollectionsInBackground
    // 하나. 넷이던 것이 selectGroup의 세 갈래를 한 줄로 모아 둘이 됐다.
    expect('getVisibleCollectionsForGroup('.allMatches(provider).length, 2,
        reason: 'selectGroup의 세 갈래가 다시 생겼다');
  });

  // 콜렉션 쪽 '모든 클립'도 같은 꼴로 모았다(정리 잡 반복 296).
  group('모든 클립(반복 296)', () {
    test('모든 클립은 -1이고 모든 폴더와 같은 값이다', () {
      // 둘은 다른 칸(그룹 id·콜렉션 id)의 값이라 같아도 섞이지 않는다.
      // 폴더 화면은 둘을 함께 봐서 '모든 클립'과 '그룹 내 모든 클립'을 가른다.
      expect(allClipsCollectionId, -1);
      expect(allClipsCollectionId, allGroupsId);
    });

    test('모든 클립을 -1로 손으로 적은 곳이 없다', () {
      const files = [
        'lib/core/state/provider/clip_provider.dart',
        'lib/core/state/provider/mixins/clip_action_mixin.dart',
        'lib/features/collection/library/presentation/sections/library_folder_section.dart',
      ];
      // 콜렉션 쪽 이름 옆, 또는 selectCollection 안의 `id == -1`.
      final pattern = RegExp(
          r'(CollectionId|selectCollection\()\s*(==|!=|\()?\s*-1\b|\bid == -1\b');
      for (final path in files) {
        final hits = File(path)
            .readAsLinesSync()
            .where((l) => !l.trimLeft().startsWith('//'))
            .where(pattern.hasMatch)
            .toList();
        expect(hits, isEmpty, reason: path);
      }
      final uses = files
          .map((f) => 'allClipsCollectionId'.allMatches(File(f).readAsStringSync()).length)
          .toList();
      // provider 하나, 지우기 둘, 폴더 화면 셋.
      expect(uses, [1, 2, 3]);
    });
  });
}
