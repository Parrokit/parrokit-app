/// 서버에 둔 문장·단어 문서의 **주인** 칸(정리 잡 반복 156).
///
/// 이 칸 하나를 **세 곳이 맞춰 쓴다**.
/// - 쓰는 쪽: `sentence_cloud_store.dart`, `word_cloud_store.dart`
/// - 읽는 쪽: 같은 두 파일의 `where(ownerIdField, isEqualTo: uid)` 조회,
///   그리고 공개 문장 가져오기의 몫 세기(`shared_sentence_repository.dart`)
/// - **보안 규칙**: `firestore.rules`가 `resource.data.ownerId ==
///   request.auth.uid`로 막고 연다. 목록 조회도 이 칸으로 걸러야 열린다
///
/// 어긋나면 조용하다. 쓰기는 규칙에 막혀 서버에 못 올라가고(단어는 기기에만
/// 남는다), 조회는 규칙이 거절하거나 빈 목록이 온다 - **다른 기기에서 내
/// 문장·단어가 통째로 안 보인다.**
library;

const String ownerIdField = 'ownerId';
