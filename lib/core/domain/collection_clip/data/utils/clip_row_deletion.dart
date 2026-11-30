import 'package:parrokit/data/local/app_database.dart';

/// 클립과 그 하위 행을 **한 트랜잭션으로** 지운다(정리 잡 반복 103).
///
/// 클립 하나에 딸린 행이 네 가지 더 있다 — 캐시 기록, 원본 참조, 구간, 태그
/// 연결. **하나라도 남으면 고아 행이 된다**(`clipId`는 `Clips`를 참조하므로
/// 지운 클립을 가리킨 채 남는다).
///
/// 전에는 이 다섯 줄이 **두 곳에 똑같이** 있었다
/// (`clip_repository_impl.deleteClipById`, 사용자가 지울 때 /
/// `clip_remote_library_sync_datasource._deleteLocalClip`, 원격에서 사라진
/// 클립을 치울 때). **지우는 표가 한 곳에만 늘면, 어느 길로 지웠는지에 따라
/// 고아 행이 남는다.**
///
/// 트랜잭션으로 묶는 까닭은 중간에 끊겼을 때 **반만 지워진 클립**을 남기지
/// 않는 것이다.
///
/// 하위 행을 먼저, 클립을 마지막에 지운다.
Future<void> deleteClipRows(AppDatabase db, int clipId) async {
  await db.transaction(() async {
    await (db.delete(db.clipCacheEntries)
          ..where((c) => c.clipId.equals(clipId)))
        .go();
    await (db.delete(db.clipSourceRefs)..where((c) => c.clipId.equals(clipId)))
        .go();
    await (db.delete(db.segments)..where((s) => s.clipId.equals(clipId))).go();
    await (db.delete(db.clipTags)..where((ct) => ct.clipId.equals(clipId)))
        .go();
    await (db.delete(db.clips)..where((c) => c.id.equals(clipId))).go();
  });
}
