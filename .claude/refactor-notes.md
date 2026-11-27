# 리팩터링 노트 (2026-11-27 시작)

사용자 지시: **"버전 올리지 말고. 그냥 버그 안 나는 선에서 정교하게 작업해."**
(남은 주간 한도를 쓰려는 것. 사용자는 자리에 없다.)

## 지킬 것

- **버전을 안 올린다.** `pubspec.yaml`의 `version`은 `2.0.0+130` 그대로
- **동작을 바꾸지 않는다.** 바뀌는 것이 있으면 그 커밋 메시지에 무엇이 어떻게 바뀌는지 적는다
- 브랜치 **`refactor/careful-cleanup`**에서만 커밋한다. `dev`는 그대로 둔다
  (ASC에 올라가 제출을 기다리는 빌드 130에 급한 수정이 필요해지면 `dev`에서 바로 뽑을 수 있게)
- **사용자의 커밋 안 된 작업은 고치지도 올리지도 않는다**:
  `lib/features/home/dashboard/presentation/nest_preview.dart`,
  `.../stage_preview_screen.dart`, `.../parrot_frames.dart`, `pubspec.yaml`,
  `assets/characters/new_parrot/`, `assets/icons/store_ads_removed.png`
  - 이 파일들을 안 건드려야 `git checkout dev`로 돌아갈 때 안 걸린다
- `functions/`, `firestore.rules`, 의존성은 안 건드린다(배포나 기기 확인이 필요하다)
- 화면 글귀·여백은 안 건드린다. **파일을 길이 때문에 쪼개지 않는다**
  (CLAUDE.md가 파일 길이를 규칙으로 두지 않는다)
- 시뮬레이터는 쓰지 않는다(사용자와 같이 쓰는 기기다)
- 커밋 하나에 한 가지. 커밋마다 `flutter analyze` 깨끗 + `flutter test` 통과
- `git add`는 파일을 하나씩 짚는다(`-A`, `.` 금지). 푸시 안 함. Co-Authored-By 안 붙임
- 다 끝나면 **`git checkout dev`로 돌아온다**

## 할 일 (안전한 순서)

1. **앱 쪽 coins→parrots 쓰기 걷어내기**
   - `firebase_user_service.dart`의 `loadUserDocument`(297줄쯤),
     `loadUserDocumentByDisplayName`(377줄쯤), `watchUserById`(399줄쯤)가
     `_coinsToParrotsMigration.migrateLegacyCoinsField(...)`를 `await`한다
   - 그 함수는 `userRef.set({coins: delete, parrots: ..}, merge)`를 한다.
     **11-25 `firestore.rules`가 앱의 `parrots`·`coins` 쓰기를 막으므로 이 쓰기는
     permission-denied로 던지는 것밖에 못 한다.** try/catch도 없다
   - 그래서 옛 `coins` 칸이 남은 문서는 읽기 자체가 실패로 처리된다
     (`user_repository.dart:59`가 삼키고 `serverUser = null`). 구독 스트림도 매번 오류
   - 화면에 보이는 잔액은 `readParrots`(parrots + coins)가 이미 맞게 낸다.
     서버 `wallet.ts`의 `readWallet`은 `parrots ?? coins`로 읽고 첫 장부 쓰기에서 `coins`를 지운다
   - 고칠 것: 세 군데의 호출과 `migrateLegacyCoinsField`를 지운다. `asyncMap`은 그대로 둔다(최소 변경)
2. **사용자 글이 찍히는 `debugPrint` 정리**
   - `debugPrint`는 출시 빌드에서도 찍힌다(덮어쓰는 곳 없음을 확인했다)
   - `chat_bot_provider.dart:209`가 사용자가 친 글(`text=$text`)을,
     `phrase_recognizer.dart:64`가 인식된 말을 기기 로그에 남긴다
   - CLAUDE.md 최소 규칙: 민감한 사용자 데이터를 로그에 남기지 않는다
   - `AppLogger.d`로 바꾼다. **먼저 logger 패키지의 기본 필터가 출시에서 조용한지 확인한다**
   - 대상 6개 파일 24곳: chat_bot_sheet 7, chat_bot_provider 7, ai_chat_repository_impl 3,
     phrase_recognizer 5, cloud_sentence_assist 1, practice_log 1
     (`grep`에 26줄이 걸리지만 둘은 다른 파일의 주석이다. 그대로 둔다)
3. **요청 id 만들기 한곳으로**
   - 같은 꼴이 셋: `reward_service.dart`의 `newRewardRequestId`(`rw`),
     `example_credits.dart`의 `ExampleCredits.newRequestId`(`ec`),
     `exchange_request_id.dart`(`ex`)
   - 서버 `requestIdOf`가 받는 꼴은 `[A-Za-z0-9_-]{8,64}`. 틀리면 조용히 새 id를 만든다
   - **연습 보상은 부를 때마다 새 id가 맞다**(round6-audit 반복 46). 그 뜻은 바꾸지 않는다
   - 바깥 이름(`newRewardRequestId`, `ExampleCredits.newRequestId`)은 그대로 둔다
4. **죽은 코드 후보 보고** — 저장소의 `dead-code-cleanup` 스킬을 쓴다.
   **지우지 않는다**(스킬 규칙: 사용자 승인 없이 삭제 금지). 후보만 이 파일에 적는다

## 하지 않기로 한 것

- 큰 화면 파일 쪼개기(`sentence_collection_preview.dart` 3,014줄 등): 길이는 규칙이 아니고,
  화면은 기기에서 봐야 하는데 지금 볼 수 없다
- 서버(`functions/`) 정리: 배포해야 반영되고 챗봇·TTS는 눌러 볼 수단이 없다
- 의존성 올리기(TypeScript 6 / typescript-eslint, firebase-functions)

## 한 일

(아래에 커밋마다 적는다)

### 1. 앱 쪽 coins→parrots 쓰기를 걷어냈다

- 고친 곳: `firebase_user_service.dart`(세 군데 호출 삭제),
  `coins_to_parrots_migration.dart`(`migrateLegacyCoinsField` 삭제, 읽기만 남김),
  `migrations/README.md`(경로와 동작을 지금대로)
- 시험: `test/core/infrastructure/services/firebase/firebase_user_service_legacy_coins_test.dart` 5개.
  **옛 코드로 돌리면 4개가 실패하는 것을 확인했다**(읽으면서 문서를 고치기 때문)
- **바뀌는 동작은 하나**: 옛 `coins` 칸이 남은 문서를 읽을 때 더는 쓰기를 시도하지 않는다.
  그래서 그런 문서도 읽힌다. 보이는 잔액(`parrots + coins`)은 전과 같다
- 재 본 것
  - 규칙: `firestore.rules` 88~98줄이 `parrots`·`coins`가 닿는 update를 막는다.
    남의 문서는 그 전 규칙에서도 못 썼다(저장소에 남은 가장 옛 규칙부터 주인만 쓸 수 있었다)
  - 누가 걸리나: `coins`→`parrots` 이름 바꾸기가 2026-05-27(`22ce8c93`), 옮기는 코드가 06-02(`b6e726be`),
    App Store 첫 출시가 07-13(규칙 주석). **그래서 옛 칸이 남을 수 있는 것은 출시 전 계정뿐이다**
  - 실제로 그런 문서가 몇 개인지는 **재지 않았다**(운영 DB를 읽어야 한다)
- 이 쓰기 때문에 실패하던 자리(코드로 따라가 봤다. 기기에서 다시 내 보지는 않았다)
  - `user_repository.dart`의 이메일 로그인(163줄쯤)과 이메일 인증 뒤 새로 읽기(373줄쯤):
    `loadUserDocument`를 try 없이 부른다. 옛 칸이 남은 계정은 **이메일 로그인이 예외로 끝났다**
  - `block_repository_impl.dart`: 차단 목록(`Future.wait`)에 그런 사람이 하나 있으면 목록 전체가 실패,
    그런 사람을 닉네임/uid로 찾아 차단하는 것도 실패
  - `community_provider.dart`의 작성자 정보: 실패를 캐시에 안 넣으므로 그릴 때마다 다시 읽고 다시 거절당했다
  - 구글·카카오·네이버·애플 로그인과 앱 시작은 try로 삼켜서 막히지 않았다(잔액만 캐시 값)
- 빌드 130(제출 대기)에는 이 쓰기가 그대로 들어 있다. 위 까닭으로 걸리는 사람은 출시 전 계정뿐이라
  **빌드를 다시 올릴 일은 아니다**
- 손대지 않고 적어만 두는 것
  - 서버 `readWallet`은 `parrots ?? coins`다. 두 칸이 **같이** 있으면 `coins`를 버리고 첫 장부 쓰기에서 지운다.
    앱은 둘을 더해 보여 준다. 두 칸이 같이 있는 문서는 생길 까닭이 거의 없지만(앱이 옮길 때 한 번에 썼다) 재지 않았다
  - `FirebaseUserService.addParrots`·`addCrackers`는 지금도 문서를 직접 쓴다. 규칙 주석대로
    debug 빌드의 광고 보상 길에만 남아 있고 규칙이 막는다. `addCrackers`의 주석("지금은 앱이 자기 문서의
    크래커를 쓸 수 있어서")은 옛말이다

### 2. `debugPrint` 24곳을 `AppLogger`로 바꿨다

- 고친 곳(6개 파일): `chat_bot_sheet.dart` 7, `chat_bot_provider.dart` 7,
  `ai_chat_repository_impl.dart` 3, `phrase_recognizer.dart` 5,
  `cloud_sentence_assist.dart` 1, `practice_log.dart` 1
- 23곳은 `AppLogger.d`, 챗봇 전송 실패 한 곳(`ai_chat_repository_impl.dart`의 catch)은 `AppLogger.w`.
  글귀는 한 글자도 안 바꿨다
- **바뀌는 동작**: 출시 빌드에서 이 줄들이 기기 로그에 더는 안 찍힌다. 개발 빌드에서는 앞에
  `[DEBUG]`(실패 줄은 `[WARNING]`)가 붙어 그대로 찍힌다
- 재 본 것
  - `debugPrint`는 출시 빌드에서도 찍힌다: `lib`·`test`에 `debugPrint =`로 덮어쓰는 곳이 없다
  - `AppLogger`는 출시에서 조용하다: logger 2.7.0의 기본 필터 `DevelopmentFilter`는 `assert` 안에서만
    참이 된다(pub cache의 `development_filter.dart`). 앱에 `Logger.level`·`Logger.defaultFilter`를 바꾸는 곳이 없다.
    Crashlytics로 가는 것은 `AppLogger.e`뿐이고 이번에 `.e`로 올린 것은 없다
  - 사용자 글이 찍히던 줄: `chat_bot_provider.dart`의 `text=$text`(챗봇에 친 글),
    `phrase_recognizer.dart`의 `heard: "..."`와 `practice_log.dart`의 `heard="..."`(인식된 말),
    `chat_bot_provider.dart`의 `actionData=`·추천 대본(AI가 만든 글)
  - `lib`에 `print(`·`stdout`·`stderr`·`dart:developer`는 없다
- 포맷: 다섯 파일은 원래 `dart format`이 깨끗했고 바꾼 뒤에도 깨끗하다. `chat_bot_sheet.dart`는 원래부터
  포맷과 달라서 돌리지 않고, 80자를 넘게 된 한 줄만 손으로 접었다
- 하지 않은 것: `debugPrint`가 다시 생기지 않게 막는 시험은 붙이지 않았다
  (개발하다 잠깐 찍어 보는 것까지 시험이 막으면 방해가 된다)

### 3. 요청 id 만들기를 한곳으로 모았다

- 새 파일: `lib/core/shared/utils/request_id.dart`의 `newLedgerRequestId(prefix, {random})`.
  꼴은 `{앞머리}{지금 시각(µs)}{난수 0~2^20-1}`
- 그쪽을 부르게 바꾼 곳: `reward_service.dart`의 `newRewardRequestId()`(`rw`),
  `example_credits.dart`의 `ExampleCreditsService.newRequestId()`(`ec`),
  `exchange_request_id.dart`(`ex`). **바깥 이름과 부르는 쪽은 그대로다**
- 시험: `test/core/shared/utils/request_id_test.dart` 6개. 세 곳 모두 서버가 받는 꼴
  (`[A-Za-z0-9_-]{8,64}`)인지 본다. 전에는 환전만 이 시험이 있었다
- **바뀌는 것 하나**: `rw`·`ec` id의 시각 자리가 ms(13자리)에서 µs(16자리)로 길어진다. 환전(`ex`)은 원래 µs였다.
  길이는 19~25자로 서버 한도(8~64) 안이다
  - 서버는 이 id를 뜯어 보지 않는다. `requestIdOf`로 꼴만 보고 장부 키 뒤에 붙인다
    (`practice_reward_`, `example_credits_`, `assist_credits_`, `exchange_`). 앱에도 id를 뜯어 보는 곳이 없다
- **언제 새로 만들고 언제 다시 쓰는지는 안 바꿨다**: 연습 보상은 부를 때마다 새 id(6차 반복 46에서 그게 맞다고 봤다),
  몫 사기(`assist_usage_section.dart`의 `_pendingBuyIds`)와 환전은 끝날 때까지 같은 id
- 손대지 않은 것: TTS(`tts_remote_data_source.dart`)와 자막(`remote_caption_draft_service.dart`)은 `Uuid().v4()`를 쓴다.
  그 꼴(36자, 16진수와 `-`)도 서버가 받는다. 자막 쪽 id는 저장 경로에도 들어가서 그대로 뒀다

