// 클립에 태그를 붙이는 일이 한 곳에 있다(정리 잡 반복 313).
//
// '이름으로 찾거나 만들기'가 두 파일에, '클립에 붙이기(이미 붙었으면 그대로)'가
// 세 자리에 똑같이 있었다 — 클립 만들기·고치기, 원격 목록 받기.
//
// 실행: flutter test test/core/domain/clip_tagging_test.dart
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/utils/clip_tagging.dart';
import 'package:parrokit/data/local/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase.withExecutor(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> clip() => db.into(db.clips).insert(
      ClipsCompanion.insert(title: 'c', filePath: '/c.mp4', durationMs: 1));

  test('같은 이름이면 같은 태그, 처음이면 만든다', () async {
    final a = await ensureTagId(db, '여행');
    final again = await ensureTagId(db, '여행');
    final b = await ensureTagId(db, '일본');
    expect(again, a);
    expect(b, isNot(a));
    expect((await db.select(db.tags).get()).map((t) => t.name),
        unorderedEquals(['여행', '일본']));
  });

  test('붙이고, 같은 태그를 또 붙여도 한 줄', () async {
    final c = await clip();
    await attachTagToClip(db, c, '여행');
    await attachTagToClip(db, c, '여행');
    await attachTagToClip(db, c, '일본');
    final rows = await db.select(db.clipTags).get();
    expect(rows, hasLength(2));
    expect(rows.every((r) => r.clipId == c), isTrue);
    expect(await db.select(db.tags).get(), hasLength(2));
  });

  test('다른 클립은 같은 태그를 함께 쓴다', () async {
    final c1 = await clip();
    final c2 = await clip();
    await attachTagToClip(db, c1, '여행');
    await attachTagToClip(db, c2, '여행');
    expect(await db.select(db.tags).get(), hasLength(1));
    expect(await db.select(db.clipTags).get(), hasLength(2));
  });

  test('태그를 만들고 붙이는 곳은 이 파일뿐이다', () {
    final owners = <String>[];
    for (final file in Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'))) {
      final code = file.readAsStringSync();
      if (code.contains('ClipTagsCompanion.insert(') ||
          code.contains('TagsCompanion.insert(name')) {
        owners.add(file.path);
      }
    }
    expect(owners,
        ['lib/core/domain/collection_clip/data/utils/clip_tagging.dart']);
  });
}
