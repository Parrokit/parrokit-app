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
   - 대상 8개 파일 26곳: chat_bot_sheet 7, chat_bot_provider 7, ai_chat_repository_impl 3,
     phrase_recognizer 5, cloud_sentence_assist 1, practice_log 1 (+주석 둘은 그대로)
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
