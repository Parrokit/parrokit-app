import 'package:parrokit/data/local/app_database.dart';

/// 클립을 id로 집는다. **없으면 터진다**(정리 잡 반복 120).
///
/// 전에는 이 일곱 줄이 **네 곳에 같게** 있었다 — 옮기기 쪽 셋
/// (`clip_migration_repository_impl`)과 캐시 지우기 하나
/// (`clip_file_sync_datasource`). 담는 칸 이름(`target` / `clip`)만 달랐다.
///
/// **왜 한 곳에 두나**: 없을 때 터뜨리는 말이 사람에게 간다
/// (`userErrorMessage`가 한국어 짧은 글은 그대로 보여 준다). 네 곳이 저마다
/// 적으면 **한 곳만 다른 말로 알리거나, 터뜨리지 않고 조용히 지나간다** —
/// 뒤의 코드는 클립이 있다고 믿고 쓰므로 그때는 더 엉뚱한 자리에서 터진다.
Future<Clip> requireClipById(AppDatabase db, int clipId) async {
  final clip = await (db.select(db.clips)
        ..where((c) => c.id.equals(clipId))
        ..limit(1))
      .getSingleOrNull();
  if (clip == null) {
    throw StateError('클립을 찾을 수 없습니다.');
  }
  return clip;
}
