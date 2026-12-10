// 한국 자정 기준 '하루' 열쇠(정리 잡 반복 323).
//
// 같은 두 줄이 XP 하루치(`parrot_xp_day`), 문장 활동 하루치
// (`sentence_activity_store`), 공유 한도 문서 id(`shared_sentence_repository`)에
// 따로 있었다. 공유 한도 id는 `firestore.rules`의 `shareDayKey()`가, 문장 도움
// 한도는 서버 `sentenceAssist.ts`의 `todayKst()`가 같은 글을 만든다 — 앞에 0을
// 붙이지 않는다('2026-1-5'). 한 곳만 0을 붙이거나 시차를 바꾸면 그 일만 날짜가
// 어긋나 규칙에 막히거나 하루치가 엉뚱한 날에 넘어간다.

/// [now]의 한국 날짜를 'y-m-d'(앞 0 없음)로.
String kstDayKey(DateTime now) {
  final kst = now.toUtc().add(const Duration(hours: 9));
  return '${kst.year}-${kst.month}-${kst.day}';
}
