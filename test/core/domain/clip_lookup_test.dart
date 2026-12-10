// 클립을 id로 집는 일이 **한 곳**에 있다(정리 잡 반복 120).
//
// 전에는 이 일곱 줄이 네 곳에 같게 있었다 — 옮기기 쪽 셋과 캐시 지우기 하나.
// **없을 때 터뜨리는 말이 사람에게 간다**(userErrorMessage가 한국어 짧은 글은
// 그대로 보여 준다). 네 곳이 저마다 적으면 한 곳만 다른 말로 알리거나,
// 터뜨리지 않고 조용히 지나간다 — 뒤의 코드는 클립이 있다고 믿고 쓴다.
//
// 실행: flutter test test/core/domain/clip_lookup_test.dart
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/utils/clip_lookup.dart';
import 'package:parrokit/core/shared/utils/user_error_message.dart';
import 'package:parrokit/data/local/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  Future<int> seed(String title) => db.into(db.clips).insert(
      ClipsCompanion.insert(
          title: title, filePath: '/tmp/$title.mp4', durationMs: 1000));

  test('있으면 그 클립을 돌려준다', () async {
    final id = await seed('mine');
    final clip = await requireClipById(db, id);
    expect(clip.id, id);
    expect(clip.title, 'mine');
  });

  test('여럿 중에서 그 id의 것만 집는다', () async {
    await seed('other');
    final id = await seed('mine');
    expect((await requireClipById(db, id)).title, 'mine');
  });

  // 조용히 null을 돌려주면 뒤의 코드가 클립이 있다고 믿고 쓴다.
  test('없으면 터진다', () async {
    await expectLater(
        requireClipById(db, 9999), throwsA(isA<StateError>()));
  });

  // 터뜨리는 말이 사람에게 간다. 영어였다면 'userErrorMessage'가 덮어 버린다.
  test('터뜨리는 말이 사람에게 그대로 간다', () async {
    try {
      await requireClipById(db, 9999);
      fail('터지지 않았다');
    } catch (e) {
      expect(userErrorMessage(e, fallback: '대신 쓰는 말'), '클립을 찾을 수 없습니다.');
    }
  });

  group('손으로 적어 둔 곳이 없다', () {
    String code(String path) => File(path)
        .readAsLinesSync()
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');

    // 자리를 이름으로 적지 않고 **범위로** 본다(반복 101). 클립 표를 id로
    // 집어 없으면 터뜨리는 자리만 집는다.
    test('집는 곳이 lib 전체에 한 곳뿐이다', () {
      final owners = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) =>
              code(file.path).contains("throw StateError('클립을 찾을 수 없습니다.')"))
          .map((file) => file.path)
          .toList();
      expect(owners, [
        'lib/core/domain/collection_clip/data/utils/clip_lookup.dart',
      ]);
    });

    test('네 자리가 공용 것을 부른다', () {
      final uses = {
        'lib/core/domain/collection_clip/data/repositories/clip_migration_repository_impl.dart': 3,
        'lib/core/domain/collection_clip/data/datasources/clip_file_sync_datasource.dart': 1,
      };
      uses.forEach((path, count) {
        expect('requireClipById(db, clipId)'.allMatches(code(path)).length, count,
            reason: path);
      });
    });

    // 한 건만 집어야 한다. limit을 빼면 같은 id가 여럿일 때 getSingleOrNull이
    // 터진다(드리프트가 'too many rows'로).
    test('한 건만 집는다', () {
      final source =
          code('lib/core/domain/collection_clip/data/utils/clip_lookup.dart');
      expect(source, contains('..limit(1)'));
      expect(source, contains('..where((c) => c.id.equals(clipId))'));
    });
  });
}
