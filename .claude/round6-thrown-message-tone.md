# 던진 말 중 사람에게 보이는 격식체 (정리 잡 반복 130)

`userErrorMessage`는 **한글이 있고 짧고 경로가 없는 글**을 '앱이 적어 둔 까닭'
으로 보고 **그대로 보여 준다**. 그래서 아래 `throw`의 말은 **화면 글귀와
같다.** 앱 말투는 '~어요'인데 이것들은 '~습니다/~합니다'다.

**정리 잡이 고치지 않았다** — 글귀를 바꾸는 일이라 사용자 몫이다.
수는 `test/qa/thrown_message_tone_test.dart`가 못 박아 둔다(늘면 깨진다).


## lib/core/domain/collection_clip/data/datasources/clip_file_sync_datasource.dart

- 46: `로컬 파일을 찾을 수 없습니다.`
- 77: `원격 저장 방식이 올바르지 않습니다.`
- 97: `로컬 원본 파일을 찾을 수 없습니다.`
- 114: `업로드할 재생 캐시를 준비하지 못했습니다.`
- 167: `로컬 저장본은 캐시로 지울 수 없습니다.`
- 243: `서버 파일 경로를 찾을 수 없습니다.`
- 259: `클라우드 원본 정보를 찾을 수 없습니다.`

## lib/core/domain/collection_clip/data/datasources/clip_source_ref_datasource.dart

- 94: `원격 저장 방식이 올바르지 않습니다.`
- 104: `원격 저장 제공자가 올바르지 않습니다.`
- 138: `현재 소유자의 원격 원본 정보를 찾을 수 없습니다.`

## lib/core/domain/collection_clip/data/datasources/clip_thumbnail_datasource.dart

- 201: `서버 썸네일 경로를 찾을 수 없습니다.`
- 217: `클라우드 썸네일 정보를 찾을 수 없습니다.`

## lib/core/domain/collection_clip/data/repositories/clip_migration_repository_impl.dart

- 91: `서버 저장하려면 로그인이 필요합니다.`
- 109: `업로드할 파일을 찾을 수 없습니다.`
- 429: `업로드할 파일을 찾을 수 없습니다.`
- 644: `현재 계정의 원격 원본 정보를 찾을 수 없습니다.`
- 808: `Google Drive 연동이 취소되었습니다.`

## lib/core/domain/collection_clip/data/utils/clip_lookup.dart

- 19: `클립을 찾을 수 없습니다.`

## lib/core/infrastructure/repositories/user_repository.dart

- 471: `로그인이 필요합니다.`

## lib/core/infrastructure/services/cloud/google_drive_storage_service.dart

- 241: `Google Drive 파일 ID를 받지 못했습니다.`
- 342: `Google Drive JSON 파일 ID를 받지 못했습니다.`
- 687: `Google Drive 폴더 ID를 받지 못했습니다.`
- 837: `Google Drive access token을 받을 수 없습니다.`
- 866: `Google Drive 파일 경로가 올바르지 않습니다.`
- 899: `Google Drive 연결이 필요합니다.`

## lib/core/infrastructure/services/firebase/firebase_user_service.dart

- 210: `유저 정보를 찾을 수 없습니다.`
- 271: `유저 정보를 찾을 수 없습니다.`

## lib/features/collection/clip/shorts/presentation/widgets/shorts_page.dart

- 251: `재생할 파일을 찾을 수 없습니다.`

## lib/features/community/block/domain/usecases/block_user_usecase.dart

- 20: `자기 자신은 차단할 수 없습니다.`
- 41: `자기 자신은 차단할 수 없습니다.`

## lib/features/community/block/domain/usecases/unblock_user_usecase.dart

- 13: `차단 해제할 사용자가 필요합니다.`

## lib/features/community/vote/data/repositories/community_repository_vote.dart

- 21: `게시글을 찾을 수 없습니다.`
- 24: `이미 투표한 게시글입니다.`
- 30: `투표 항목이 존재하지 않습니다.`
- 35: `유효하지 않은 투표 항목입니다.`

## lib/features/content-studio/captioning/data/services/clip_load_service.dart

- 47: `편집할 클립을 찾을 수 없습니다.`

## lib/features/content-studio/captioning/data/services/remote_caption_draft_service.dart

- 90: `자동 자막 파일을 찾을 수 없습니다.`
- 164: `자동 자막용 오디오 변환에 실패했습니다.`

## lib/features/content-studio/video/domain/validators/video_validator.dart

- 7: `대사나 상황 프롬프트 중 하나는 입력해야 합니다.`

모두 39개.
