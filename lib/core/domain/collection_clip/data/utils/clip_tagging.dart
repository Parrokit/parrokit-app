import 'package:drift/drift.dart';

import 'package:parrokit/data/local/app_database.dart';

// 클립에 태그를 붙이는 일(정리 잡 반복 313).
//
// '이름으로 태그를 찾고 없으면 만들기'가 두 파일에(`clip_repository_impl`,
// `clip_remote_library_sync_datasource`) 똑같이, '클립에 붙이기(이미 붙었으면
// 그대로)'가 세 자리에(클립 만들기·고치기, 원격 목록 받기) 똑같이 있었다.
// 한 길만 겹침 무시(insertOrIgnore)를 빠뜨리면 같은 태그를 두 번 단 클립에서
// 그 길로 저장할 때만 넘어진다.

/// 이름이 [name]인 태그 id. 없으면 만든다.
Future<int> ensureTagId(AppDatabase db, String name) async {
  final found = await (db.select(db.tags)..where((t) => t.name.equals(name)))
      .getSingleOrNull();
  if (found != null) return found.id;
  return db.into(db.tags).insert(TagsCompanion.insert(name: name));
}

/// [clipId] 클립에 이름이 [name]인 태그를 붙인다. 이미 붙어 있으면 그대로다.
Future<void> attachTagToClip(AppDatabase db, int clipId, String name) async {
  final tagId = await ensureTagId(db, name);
  await db.into(db.clipTags).insert(
        ClipTagsCompanion.insert(clipId: clipId, tagId: tagId),
        mode: InsertMode.insertOrIgnore,
      );
}
