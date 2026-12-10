# 6차 — 출시 점검 (항상 최신)

시작: 2026-11-25 밤. 30분마다 예약된 세션 루프. 지시는 `.claude/round6-loop.md`.

5차(반복 505, 2026-11-18에서 멈춤)는 화면 다듬기였다. 6차는 돈·데이터 유실·심사·보안·
배포 어긋남만 본다. 글귀와 여백은 보지 않는다.

**앱은 이미 App Store에 나가 있다**(무료, [id6751800510](https://apps.apple.com/kr/app/id6751800510),
업데이트 기록 있음). 안 나간 것은 **유료 구독 층**이다. 그래서 급한 순서가 둘로 갈린다.

- **이미 쓰고 있는 사람을 다치게 하는 것** — 데이터가 사라지거나 앱이 깨지는 것.
  내일 고쳐도 되는 일이 아니다. 지금 당장 누군가 겪고 있을 수 있다
- **유료를 켜기 전에 끝내야 하는 것** — 상품 등록, 사업자 정보, 결제 대사

11-25에 이것을 "출시 전 점검"으로 잘못 적었다. 앱이 안 나간 줄 알고 썼다.

---

## 지금 남은 것 (ASC 값은 2026-11-26 14:0x에 쟀다. 그 뒤로는 못 봤다)

**제출까지 네 걸음 남았다.** 아래 표의 것들은 다 들어가 있다.

> **11-27 23:0x 기준 덧붙임.** ASC는 그날 밤부터 브라우저 세션이 끊겨 **다시 재지 못했다**
> (로그인은 사용자 몫이다). 그래서 아래 ✅들은 **11-26에 본 값**이다. 그 사이 사용자가
> 무엇을 바꿨다면 다를 수 있다.

| | 상태 |
|---|---|
| 2.0.0 버전 기록 | ✅ 있다 |
| 빌드 `2.0.0 (130)` | ✅ 붙어 있다 |
| 스크린샷 | ✅ `10 of 10` (1206×2622) |
| 심사용 로그인 정보 | ✅ 여섯 칸 다 참 |
| What's New·설명·키워드 | ✅ 들어 있다 |
| 수출 규정 서류 | ✅ 필요 없다 |

### 1. 배포 방식을 수동으로 (10초)

ASC → 2.0.0 → 맨 아래 **App Store Version Release** →
`Manually release this version` → **Save**

지금 `Automatically release this version`이 켜져 있다(라디오 상태를 직접 읽었다).
약관 시행일이 **12-01**인데 오늘이 11-26이다. 자동으로 두면 심사 통과하는 대로
**시행 전 약관을 달고 나간다.**

### 2. ⚠️ 개인정보 방침·이용약관 주소와 App Privacy 신고 (반복 39·53)

- 스토어가 가리키는 **방침이 옛것**이고 "영상은 서버에 저장되지 않습니다"가 **세 군데**
  적혀 있다(제2조·제8조·제10조). **R2로 옮긴 뒤로 거짓이다**
- **약관도 같이 고쳐야 한다**(반복 53에서 찾았다). 방침만 고치면 약관이 남는다
  - 제5조 3항 "영상 원본을 영구 보관하지 않습니다" — 같은 거짓이다
  - 제2·4조가 재화를 아직 **'코인'**이라 부른다. 앱은 05-27에 **패롯**으로 바꿨다
  - 약관은 구독·패롯·크래커·환전·커뮤니티·광고를 **아예 모른다**
- 두 페이지의 '버전 선택'에 **`2026.03.21`이 유일한 선택지**다(11-27 16:3x에 쟀다).
  12-01 새 글은 공개 사이트에 아직 안 올라갔다
- App Privacy 신고가 **8개월 전 것**이다. 구독을 파는데 `Purchases`가 빠져 있다

자세한 것은 아래 2-2번·2-3번·2-4번.

### 3. 구독 상품 8개 (손이 좀 간다)

상품마다 → `Review Information` → `Screenshot` →
**`store-assets/iap-review/paywall.png`** → 각각 **`Add for Review`**

8개 다 같은 사진을 써도 된다. 상품 목록과 Apple ID는
`store-assets/iap-review/README.md`에 있다.
**스토어 스크린샷과 다른 사진이다** — 헷갈리기 쉽다.

### 4. 제출

빌드와 구독이 같이 나간다. 12-01 지나면 **직접 배포를 누른다.**

### 그 밖에 (제출을 막지는 않는다)

- **배포 대기 하나**: 차단한 사람의 댓글 알림을 막는 것(반복 62, 서버 코드).
  명령은 아래 '배포 필요'에 있다. 급하지 않다 — 지금 커뮤니티 활동이 0이다
- **커밋 안 된 앵무새 작업**: 지금 그대로 커밋하면 빌드 130과 맞는다(반복 65에서 다시 쟀다)
- **11-27에 고친 앱 코드 여덟 가지는 130에 안 들어간다.** 다음 판에 나간다
  (환전·질문·TTS·자막의 두 번 깎임, Drive 되돌리기, 계정 캐시, 잠김 기록, 둘러보기 차단)
- 안건은 아래 '안건'에 아홉 가지가 있다. 하나도 제출을 막지 않는다

---

### 정하실 것 (급하지 않다, 다음 판 거리)

| | 안건 |
|---|---|
| 1 | 앵무새 GIF 작업 — **코드리뷰 끝났고 내도 된다.** 커밋만 하면 됨 |
| 2 | `users` 읽기 노출 — 이메일·푸시 토큰이 다른 사용자에게 보인다 |
| 3 | 저장 한도 구멍 — finish를 안 부르면 무한 업로드 |
| 4 | 클립 공개 주소 — 방침 글과 실제가 다르다 |
| 5 | ~~환전 `requestId`~~ — **반복 44에서 고쳤다.** 다음 판에 나간다 |
| 6 | 웹훅 놓쳐 잠긴 사람 |
| 7 | 유료 전환 (사업자등록·BRN) |
| 8 | `AppLogger.w` → `.e` 어디까지 |

자세한 것은 아래 '막고 있는 것'과 '안건'에 있다.

### 알아 두실 것

- **돌고 있는 1.0.5는 재화 쪽이 막혀 있다**(환전·질문 올리기·채택 보상).
  11-25 규칙 배포 탓이고, 그냥 두기로 정하셨다. **2.0.0이 나가면 풀린다**
- 자동 자막·챗봇·TTS·광고 보상은 1.0.5에서도 **멀쩡히 돈다**
- 서버 로그가 조용하다. 터지는 함수가 없다(**11-27 16:0x에 다시 쟀다. 그대로다**)
- **아직 아무도 돈을 쓰지 않았다**(반복 52). 9시간 로그에 구독 이벤트·광고 보상·환전·
  보상 지급·몫 사기가 **0건**이다. 그래서 5번 항목의 돈 결함들은 **아직 아무도 겪지 않았다**

---

### 빌드 130과 저장소가 어긋나 있다 (반복 15에서 쟀다)

**올린 빌드에 커밋되지 않은 작업이 담겨 있다.** 앵무새 그림을 스프라이트 시트에서
GIF로 바꾸는 작업이다.

커밋 안 된 것들:
- `assets/characters/new_parrot/` (gif 512K, png 1.1M) — 새 파일
- `lib/features/home/dashboard/presentation/parrot_frames.dart` (58줄) — 새 파일
- `nest_preview.dart`, `stage_preview_screen.dart` — 스프라이트 시트 읽던 코드를
  `ParrotFrames`로 바꿈(52줄 지우고 27줄 더함)
- `pubspec.yaml` — `assets/characters/new_parrot/parrot_character.gif` 한 줄 추가

시각으로 맞춰 본 것:

| | 때 |
|---|---|
| gif 만든 때 | 11-25 23:43 |
| dart·pubspec 고친 때 | 11-25 23:50 |
| **아카이브 만든 때** | **11-26 00:04** |

아카이브가 **나중**이다. 실제로 `parrokit.ipa` 안에
`flutter_assets/assets/characters/new_parrot/parrot_character.gif`가 들어 있다
(`unzip -l`로 확인).

- **코드리뷰했다(반복 27). 그대로 내도 된다.** 아래 '앵무새 작업 코드리뷰'를 본다
- **의도한 것이면**: 커밋만 해 두면 된다. 빌드는 이미 그 상태다
- **아니면**: 되돌리고 빌드를 다시 만들어 131로 올려야 한다. 130은 못 지운다
- `flutter analyze`는 지금 상태로 **깨끗하다**(11-26 확인). 적어도 컴파일은 된다
- **`flutter test`도 통과한다**(반복 19, 11-26 05:4x). `All tests passed!`, **2,034개**.
  그 작업이 들어간 트리 그대로 돌렸다. 화면이 제대로 보이는지까지는 시험이 못 보지만,
  **깨진 데는 없다**
- 내가 만든 스토어 스크린샷도 **이 새 앵무새**다. 빌드와 어긋나지 않는다
- 내 작업이 아니라 손대지 않았다
- **11-27 22:3x에 다시 쟀다(반복 65). 그대로다.** 고친 때가 다섯 파일 모두
  11-25 23:43~23:50이고 아카이브가 11-26 00:04다. **그 뒤로 아무도 건드리지 않았다**
  (오늘 쌓은 커밋 32개 가운데 이 파일을 건드린 것이 하나도 없다)
- `pubspec.yaml`의 커밋 안 된 줄은 **에셋 한 줄뿐이다**
  (`- assets/characters/new_parrot/parrot_character.gif`). **버전은 올리지 않았다** —
  `2.0.0+130` 그대로다
- 그래서 **지금 그대로 커밋하면 빌드 130과 맞는다.** 되돌리거나 다시 빌드할 일이 없다

### 정해 주셔야 하는 것 여섯

급한 순서다. 1번 말고는 다 다음 판(2.0.1) 일이다.

| | 안건 | 값 |
|---|---|---|
| 1 | 2.0.0 수동 배포 | 체크박스 하나. 위 2단계 |
| 2 | `users` 읽기 노출 | 이메일·푸시 토큰이 다른 사용자에게 보인다 |
| 3 | 클립 공개 주소 | 방침 글과 실제가 다르다 |
| 4 | 웹훅 놓쳐 잠긴 사람 | 돈 낸 사람이 한 달까지 잠길 수 있다 |
| 5 | 유료로 갈지 | 사업자등록·BRN과 묶여 있다 |
| 6 | `AppLogger.w` → `.e` | 취향 |

자세한 것은 아래 '안건'에 적어 두었다.

---

## 막고 있는 것 (위부터 급하다)

### 1. 이미 나간 앱에서 사용자를 다치게 하는 것

11-25 하루에만 데이터 유실 결함이 둘 나왔다. **같은 모양이 더 있는지 보는 것이 6차의 첫 일이다.**

- `initUserDocument`가 merge set이라 네트워크가 잠깐 끊긴 것도 '문서 없음'으로 보고
  `parrots`·차단 목록·`fcmTokens`를 날렸다 (고침, 미배포 아님 — 앱 코드)
- 탈퇴가 중간에 실패하면 문서는 없고 계정은 살아 있었다 (고침, 배포 완료)

둘 다 **쓰고 있는 사람이 이미 겪었을 수 있다.**

#### (반복 4에서 찾았다) **11-25 규칙 배포가 지금 돌고 있는 1.0.5를 막고 있다**

가장 큰 것이다. 재서 확인했다.

- App Store에 나가 있는 판은 **1.0.5**다(ASC 화면에서 봤다). 저장소에서 그 버전은
  `a220d4cc`, **2026-07-13**이다. 지금 저장소는 2.0.0+130이고 아직 안 나갔다
- `firestore.rules`에 적힌 '첫 출시 전이라 퍼져 있는 옛 앱이 없다'는 **틀린 전제였다**.
  6차 머리말이 바로잡은 것과 같은 착각이다
- 1.0.5는 재화를 앱이 직접 쓴다. 규칙은 `update`에서 `parrots`·`crackers`·`coins`를
  막으므로 **그 길이 전부 permission-denied가 된다**
  - `community_repository_question.dart:32` — 질문을 걸 때
    `transaction.update(userRef, {'crackers': increment(-N)})`.
    트랜잭션이 통째로 실패하므로 **질문을 못 올린다**
  - 같은 파일 83줄 — 답을 채택할 때 `increment(+N)`. **채택 보상이 안 간다**
  - **`firebase_user_service.dart:88-90` — 환전이 통째로 깨져 있다**(반복 33에서 찾았다).
    1.0.5는 환전을 **서버 없이 앱에서 직접** 한다. `runTransaction`으로
    `parrots`와 `crackers`를 같이 쓴다. `exchangeCurrency` 콜러블을 부르지도 않는다
    (그 함수는 2.0.0에서 생겼다). 규칙이 두 칸을 다 막으므로 **환전 단추가
    permission-denied로 끝난다**
  - `firebase_user_service.dart:48-50` — 사용자 문서를 갱신하며 parrots·crackers를
    같이 쓴다
  - `coins_to_parrots_migration.dart` — 옛 `coins`가 `parrots`로 안 옮겨진다
- **`create`는 안 막는다.** 새 계정 만들기는 된다. 막히는 것은 `update`뿐이다
- **그래도 규칙은 이대로 둔다.** 푸는 쪽이 '앱이 자기 패롯을 올린다'는 구멍을 다시
  여는 것이라 더 나쁘다. 2.0.0이 나가면 저절로 풀린다. 규칙 파일의 틀린 주석만
  고쳤다(동작은 그대로라 급히 배포할 것 없다)
- **그래서 2.0.0을 빨리 내는 것이 이 항목의 해법이다.** 심사에 며칠 걸리는 것을
  감안하면 지금 막혀 있는 날이 그만큼 늘어난다

#### 아직 더 볼 것

비슷한 자리를 찾는다: `catch (_)`로 실패를 삼키고 넘어가는 쓰기, merge로 덮어쓰는
기본값, 순서가 뒤집히면 반쪽이 남는 여러 단계 작업.

- 반복 4에서 본 것 중 **멀쩡한 것**: `sentence_cloud_store.dart`는 문서 하나씩
  `set`·`update`·`delete`라 목록을 통째로 덮어쓰지 않는다. `notification_prefs.dart`의
  merge는 자기 칸만 쓴다
- 반복 5에서 merge 쓰기 셋을 마저 봤다. **셋 다 멀쩡하다**
  - `clip_migration_repository_impl.dart:225` — `segments`·`tags`를 통째로 쓰지만
    값이 **로컬 Drift DB**에서 온다(`detailQueryDatasource`). 로컬 클립을 서버로
    올리는 길이라 로컬이 원본이 맞다. 네트워크가 끊겨 빈 값이 오는 꼴이 아니다
  - `library_entity_remote_sync_datasource.dart:49` — 부르는 쪽이 준 칸만 merge로
    쓴다. 문서 하나씩이고 목록을 덮지 않는다
  - `community_notification_repository_impl.dart:91,98,136` — `isRead`·`readAt`·
    `unreadNotificationCount`만 쓴다. 자기 칸만 건드린다
- 그래서 **`initUserDocument` 같은 모양은 더 안 나왔다.** 재는 기준은 '네트워크가
  잠깐 끊긴 것을 빈 값으로 보고 그 빈 값을 다시 써 넣는가'였다
- **반복 47에서 로컬 저장소 쪽도 마저 봤다. 새로 나온 것은 없다**(아래 반복 47)
- **반복 48에서 마지막 모양('순서가 뒤집히면 반쪽이 남는 여러 단계 작업')도 봤다.**
  Drive로 옮기는 길에 되돌리기가 없었다. 고쳤다(아래 반복 48). **이로써 1번 항목의
  '더 볼 것'은 비었다**

### 2. 유료를 켜기 전에 끝내야 하는 것 — 사용자가 할 일

- **ASC 구독 상품은 심사용 스크린샷 하나가 비어서 멈춰 있다.** 11-25에 App Store
  Connect를 직접 열어 봤다. 앱 자체는 이미 나가 있으니 심사와는 상관없고, **구독을 팔
  수 없을 뿐이다.** 지금 앱은 RevenueCat 페이월 대신 자체 미리보기 시트("아직 구독
  상품을 준비하는 중이에요")를 띄운다
  - **"8개가 없다 / 전부 Missing Metadata"는 틀린 기록이었다.** 구독 그룹
    `Parrokit Subscription`(22588445)에 **8개가 다 있고**, 상태는 전부
    `Prepare for Submission`이다. Missing Metadata인 것은 하나도 없다
    - 월: `sub_{light,pro,plus,max}_monthly`, 연: `sub_{light,plus,pro,max}_yearly`
  - 들어 있는 것: 가격, 판매 국가(전 지역), 한국어 표시 이름·설명(예: '라이트' /
    '광고 없이, 매달 패롯 100개와 서버 백업 10GB', '맥스 연간' / '프로에 더해 매달
    패롯 700개와 서버 백업 80GB'), 세금 분류(앱과 동일), 그룹 표시 이름 '패로킷 구독'
  - **비어 있는 것: Review Information의 Screenshot.** 상품 둘(`sub_light_monthly`,
    `sub_max_yearly`)을 열어 눈으로 봤고 둘 다 빈 `Choose File` 칸이다. 나머지 여섯은
    열어 보지 않았지만 같은 모양일 것으로 본다
  - 상품마다 띄워 두는 안내: "Your first auto-renewable subscription must be
    submitted with a new app version." **첫 구독은 새 앱 버전과 함께 제출한다**
  - **그런데 올릴 새 앱 버전이 아직 없다.** 아래 항목을 본다
  - 각 상품 화면에 `Add for Review` 단추가 있다. 누르면 상태가 바뀌므로 누르지 않았다
  - 파일 올리기는 브라우저로 내가 못 한다. 스크린샷 넣기는 사용자가 한다
  - **스크린샷은 실기기에서 찍는다. 시뮬레이터로는 못 찍는다**(반복 3에서 재 봤다).
    자세한 것은 아래 진행 기록을 본다
  - **찍은 것을 받았다(11-25).** 실기기 Paywall이 멀쩡히 뜬다. 이 한 장을 상품 8개에
    같이 올리면 된다. 화면에 있는 것: 월간/연간 고르개, 단계 넷과 값과 혜택, 아래에
    '이용 약관 · 개인정보 처리방침 · 구매 복원', '구독 시작하기'
  - **RevenueCat offering은 멀쩡하다.** 단계 넷이 다 내려오고 월/연 고르개도 돈다.
    5차에 적힌 '패키지 둘'은 지난 이야기다

- **돈 받는 쪽은 한국 세금 양식에서 막혀 있다.** 같은 날 ASC의 Business(계약·세금·입출금)를
  봤다. **여기가 진짜 문턱이다**
  - `Paid Apps Agreement` **Active**(2026-11-17 시작). `Free Apps Agreement`도 Active.
    은행 계좌도 Active. 이 셋은 뚫려 있다
  - `Republic of Korea Tax Form`이 **Missing Tax Info**다. 페이지 머리에 Apple 경고가
    떠 있다: BRN/NTS 등록번호나 그 증명서가 유효하지 않으니 한국 세금 양식을 고치라는
    것, 안 하면 **지급이 지연될 수 있다**는 것
  - BRN은 사업자등록번호다. 아래 '사업자 정보'와 같은 뿌리이고, **파는 것은 되지만
    받는 것이 막힌다**는 점에서 성격이 다르다
  - 참고: ASC의 Compliance 표에서 `Korea e-Commerce Act`는 `Active`다. 다만 이것은
    Apple 쪽 신고 기록이고, 아래 '약관·방침에 사업자 정보가 없다'는 앱 안의 표시
    의무라 **같은 것이 아니다**
- **약관·방침에 사업자 정보가 없다.** 반복 10에서 원문으로 확인했다. 약관 '문의'에
  `운영자: Parrokit 운영자` + Gmail 한 줄, 방침 제11조 `개인정보 보호책임자: Parrokit 운영자`
  + 같은 Gmail 한 줄이 전부다. 상호·대표자·사업자등록번호·주소·통신판매업 신고번호가 없고
  보호책임자도 실명이 아니다. 무료로 내고 있는 지금은 넘어가도, **인앱결제로 돈을 받는 순간 전자상거래법 표시
  의무**가 걸린다. 기억에 '예비창업패키지 때문에 사업자등록을 미룬다'가 있는데, 그 판단은
  무료일 때만 성립한다. **유료로 갈지부터 사용자가 정해야 한다**
- **약관 시행일이 2026-12-01이다.** 반복 10에서 Notion 원문을 직접 읽었다. 두 문서 모두
  **공고일 2026-11-24, 시행일 2026-12-01**이고 제목에도 '2026년 12월 1일 시행 · 현행'이
  박혀 있다. 앱이 가리키는 주소는 `info_section.dart`의 Notion 페이지 둘이다
  - **공짜로 푸는 법: 2.0.0을 수동 배포로 두고 12-01 이후에 내보낸다.** ASC 버전 기록의
    배포 방식을 `Manually release this version`으로 두면 된다. 심사는 지금 넣어도 되고,
    통과해도 내가 누르기 전에는 안 나간다. 오늘이 11-26이라 **닷새만 기다리면 된다**
  - 자동 배포로 두면 11-27~29쯤 나갈 수 있고, 그러면 시행 전 약관을 달고 나간다

### 2-2. ⚠️ App Store가 가리키는 개인정보 방침이 옛것이고, 지금 앱과 모순된다

**반복 39에서 찾았다. 심사와 법 양쪽에 걸린다.**

방침이 **두 개** 돌고 있다. 서로 다르고, 가리키는 곳도 다르다.

| 어디 | 무엇 | 시행 |
|---|---|---|
| **ASC·App Store 목록** | `https://parrokit-support.vercel.app/privacy` | **2026.03.21 (현재 시행 중)** |
| **앱 안 더보기** | Notion 페이지(`421b6c62...5561`) | 2026-12-01 |

**옛 방침(Vercel)에 지금은 거짓인 문장이 있다:**

> 단, **영상 파일 및 영상 관련 메타데이터는 회사 서버에 저장되지 않습니다.**

11-18에 R2로 옮긴 뒤로 **클립 영상이 서버(Cloudflare R2)에 저장된다.** 새 Notion
방침은 R2를 수탁업체로 적고 있는데, 스토어가 가리키는 쪽은 반대로 적고 있다.

옛 방침에 **아예 없는 것**(새 방침에는 다 있다): Cloudflare/R2, RevenueCat,
OpenAI, ElevenLabs, 광고 식별자(IDFA).

- `curl`로 확인했다: Vercel 쪽은 **살아 있다**(HTTP 200). 죽은 링크가 아니라
  **옛 내용이 현역으로 걸려 있는 것**이다
- 오늘(11-26) 기준 **실제로 시행 중인 방침은 옛 쪽**이다. 새 것은 12-01부터다
- **11-27 16:3x에 다시 쟀다(반복 52·53). 그대로다.** 페이지의 '버전 선택'에
  `2026.03.21` **하나뿐이다** — 새 방침은 공개 사이트에 아직 안 올라갔다
- **'저장하지 않는다'가 한 군데가 아니라 세 군데다**(반복 53에서 글을 다 읽었다)
  - 제2조 ℹ️ "영상 파일 및 영상 관련 메타데이터는 회사 서버에 저장되지 않습니다"
  - 제8조 "영상 파일 및 영상 메타데이터 **비저장 정책 운영**"(안전성 확보 조치로 적혀 있다)
  - 제10조 1·2항 "서버에 저장하지 않으며 … 처리 완료된 영상 데이터는 즉시 삭제되며,
    회사는 해당 데이터를 복구하거나 보관하지 않습니다"
  - 가려서 말하면: **자막 만들 때 올리는 임시 원본에는 맞는 말이다**
    (`cleanupCaptionInputs`가 하루 지난 것을 지운다). 틀린 것은 사용자가 '서버에 보관'을
    고른 **클립**이다. R2에 계속 있다. 방침은 그 둘을 가리지 않는다
- **감사가 적어 둔 '방침 제10조 5항(서명된 일회용 주소)'은 시행 중 방침에 없다.**
  이 판의 제10조는 **3항까지**다. 그 문장은 **Notion 새 방침** 것이다 — 약관 제6조 3항을
  새 약관 것으로 착각했던 것과 **같은 꼴의 혼동**이다(반복 40에서 한 번 바로잡았다).
  아래 7번 항목과 '안건'의 그 줄도 **새 방침 이야기로 읽어야 한다**

### 2-4. ⚠️ 지금 시행 중인 이용약관에는 구독 이야기가 아예 없다

> **반복 53에서 보탠 것**: 약관에는 그 밖에도 틀린 것이 둘 더 있다.
> ① 제5조 3항이 "영상 원본을 영구 보관하지 않습니다"라고 적고 있다(R2 보관 클립과 어긋난다).
> ② 제2·4조가 재화를 아직 **'코인'**이라 부른다(앱은 05-27에 **패롯**으로 바꿨다).
> **방침만 고치면 약관이 남는다.**


**반복 40에서 찾았다. 2-2번과 같은 뿌리인데 이쪽이 더 크다.**

Vercel의 이용약관도 **2026.03.21판이 "현재 시행 중"**으로 걸려 있다. 본문을 긁어
낱말을 세어 봤다.

| 낱말 | 있나 |
|---|---|
| 구독 | **없음** |
| 자동으로 갱신 | **없음** |
| 인앱결제 | **없음** |
| 패롯 / 크래커 | **없음** |

**지금 효력 있는 약관은 구독을 한 글자도 다루지 않는다.** 자동 갱신 고지도, 구독
환불 조건도, 서비스 내 재화 조항도 없다. 새 Notion 약관에는 다 있지만 **12-01
시행**이다.

#### 내가 앞서 적은 것을 바로잡는다

반복 10에서 "자동 갱신 고지는 약관 제6조 3항에 있으니 4번의 반려 위험이 낮다"고
적었다. **그 제6조는 Notion 새 약관이고, 아직 시행 전이다.** 12-01 전에 구독을
켜서 내면 **그 조항은 없는 것과 같다.**

#### 그래서 1번(수동 배포)이 그냥 좋은 게 아니라 필수에 가깝다

12-01 이후에 내보내면 셋이 한꺼번에 맞아떨어진다.

- 구독을 다루는 약관이 **시행 중**이 된다
- 자동 갱신 고지가 **효력 있는 글**에 들어간다
- 방침도 R2·RevenueCat을 적은 새 것이 시행된다

12-01 전에 내보내면 셋 다 어긋난 채로 돈을 받게 된다.

#### 한 가지 더 — 페이월이 어느 약관을 가리키나

RevenueCat 페이월 아래의 `이용 약관`·`개인정보 처리방침` 링크 주소는 RevenueCat
대시보드에 박혀 있다. **구매하는 바로 그 자리**라 여기가 제일 중요하다.
Vercel 옛 글을 가리키고 있으면 **구독을 사는 화면이 구독을 안 다루는 약관을
보여 주는 꼴**이다. 대시보드에서 한 번 보셔야 한다. 내가 못 본다

### 2-5. 약관·방침이 걸려 있는 자리 — 다 훑었다 (반복 41)

법 관련 글이 어디에 몇 개 걸려 있는지 한눈에 본다.

| 자리 | 무엇이 걸려 있나 | 상태 |
|---|---|---|
| ASC **License Agreement** | **Apple 표준 계약** | ✅ 옛 약관을 문 커스텀 EULA가 **없다** |
| ASC **Privacy Policy URL** | Vercel `2026.03.21`판 | ❌ 옛것. "영상은 서버에 저장 안 함"이 거짓 |
| **앱 안** 더보기 → 약관·방침 | Notion `12-01 시행`판 | ⚠️ 내용은 맞는데 **아직 시행 전** |
| Vercel **이용약관** | `2026.03.21`판 | ❌ **구독 조항이 통째로 없다** |
| **페이월** 아래 약관·방침 링크 | RevenueCat 대시보드에 박힘 | ❓ **못 봤다.** 구매하는 자리라 제일 중요 |

- Vercel 쪽은 `버전 선택` 고르개가 있는데 **선택지가 `2026.03.21` 하나뿐**이다.
  12-01판은 거기 안 올라가 있다(Notion에만 있다). **날짜만 바꿔 켜는 식으로는 안 된다**
- Apple 표준 계약이 걸려 있는 것은 다행이다. 커스텀 EULA가 옛 글을 물고 있었으면
  고칠 자리가 하나 더 늘었다

**정리하면 고칠 자리는 둘이다**: ASC의 Privacy Policy URL, 그리고 페이월 링크(확인 뒤).
Vercel 글 자체를 새 내용으로 갈아 끼우면 둘 다 한 번에 풀린다.

### 2-3. ⚠️ ASC의 App Privacy 신고가 8개월째 그대로다

같은 자리에서 봤다. `Published 8 months ago`.

신고된 것은 넷뿐이다: `Email Address`, `Advertising Data`, `Photos or Videos`,
`Crash Data`.

**구독을 팔면 `Purchases`를 신고해야 한다.** 지금 목록에 없다. 그 밖에 새 방침이
적고 있는데 신고에 없는 것: 계정 식별자(`User ID`), 자동 자막으로 **서버에 올라가는
음성 파일**(`Audio Data` — 방침 제3조가 "처리 완료 후 즉시 삭제"라고 적고 있으니
수집은 맞다).

- `Email Address`가 **`Used for Third-Party Advertising` / `Used for tracking purposes`**로
  신고돼 있다. 이메일을 제3자 광고에 쓰는 것이 맞는지 한 번 보셔야 한다.
  맞다면 ATT 동의가 따라붙는다

### 둘을 어떻게 할지

제일 싼 길: **ASC의 Privacy Policy URL을 새 Notion 방침으로 바꾼다.** 그러면 스토어와
앱이 같은 글을 가리킨다. 다만 새 방침은 **12-01 시행**이라, 배포를 12-01 이후로
미루는 것과 맞물린다(1번 항목의 수동 배포).

또는 Vercel 쪽 글을 새 내용으로 갈아 끼운다. 어느 쪽이든 **"영상은 서버에 저장되지
않습니다"는 지금 사실이 아니므로 고쳐야 한다.**

App Privacy 신고는 제출 전에 `Purchases`를 더하는 것이 안전하다.

### 3. (해결) App Store Connect에 올라간 빌드가 7월 것뿐이었다

**반복 6에서 찾았고 반복 9에서 닫았다.** 2026-11-26 00:20에 `2.0.0 (130)`이 올라갔고,
처리가 끝나 **`Ready to Submit`**이다(ASC TestFlight에서 확인). 이제 버전 기록의
Build 칸에서 고를 수 있다.

아래는 그때 찾은 내용 그대로 둔다.

- ASC의 TestFlight 빌드 목록에서 가장 새것이 **1.0.5 (97), 2026-07-14 업로드**다.
  전부 `Expired`. 그 위로 아무것도 없다
- 11-14부터 11-24까지 올린 `1.0.6+109 ~ +129`는 **전부 Firebase App Distribution**
  (Ad Hoc)으로 간 것이고 ASC에는 안 올라갔다. 저장소의 `ios-ship` 스킬이 그쪽이다
- 지금 저장소는 `2.0.0+130`인데 **ASC에 2.0.0 버전 기록도, 빌드도 없다**
- 그래서 지금 당장 제출할 수 있는 것이 없다. 순서가 이렇게 된다
  1. App Store용 아카이브를 만든다(`flutter build ipa`, export method `app-store`.
     Ad Hoc과 **다른 프로파일**이다)
  2. ASC에 올린다(Transporter·Xcode·`altool`). 자격 증명이 필요하다
  3. ASC에 2.0.0 버전 기록을 만들고 그 빌드를 붙인다
  4. 구독 상품 8개에 심사용 스크린샷을 넣고 `Add for Review`
  5. **빌드와 구독을 같이 제출한다**
- 1·2는 내가 거들 수 있다(빌드는 돌릴 수 있고, 올리는 것은 자격 증명이 있어야 한다).
  3~5는 브라우저 일이라 사용자가 한다

#### 아카이브는 만들었다. 내보내기에서 막힌다 (11-26)

- `flutter build ipa --release --export-method app-store`를 돌렸다.
  **아카이브는 됐다**: `build/ios/archive/Runner.xcarchive` (844.6MB).
  버전 2.0.0, 빌드 130, bundle `com.bull.parrokit`, 배포 대상 iOS 15.0
- IPA로 내보내는 데서 멈춘다:
  ```
  error: exportArchive No Accounts
  error: exportArchive Provisioning profile "iOS Team Store Provisioning Profile:
  com.bull.parrokit" doesn't include signing certificate
  "Apple Distribution: YU SEOK CHOUNG (X8P2QKDF7W)".
  ```
- **까닭: 같은 이름의 배포 인증서가 둘이고 프로파일이 옛것을 물고 있다.** 재 봤다

  | | Store 프로파일 안의 것 | 키체인에 있는 것 |
  |---|---|---|
  | 국가 | `C=US` | `C=KR` |
  | 만료 | 2027-03-13 | 2027-11-01 |

  키체인에는 새것(KR) 하나뿐이다(`security find-identity`로 확인). Ad Hoc 프로파일은
  2027-11-01 만료라 **새 인증서로 다시 만들어졌는데 Store 프로파일만 안 갔다**.
  그래서 Ad Hoc(Firebase App Distribution) 빌드는 잘 나가고 App Store용만 막힌다
- Xcode가 프로파일을 새로 만들어 주면 끝나는데 **`No Accounts`**다. 명령줄 쪽에서
  쓸 Apple ID가 Xcode에 없다
- **푸는 법(사용자가 한다. 어차피 올리는 것도 자격 증명이 필요하다)**
  1. Xcode → Settings → Accounts에 Apple ID를 넣는다
  2. 아카이브를 연다: `open build/ios/archive/Runner.xcarchive`
  3. Organizer에서 **Distribute App → App Store Connect**.
     Xcode가 Store 프로파일을 새 인증서로 다시 만들고 **올리는 것까지 한 번에 한다**
  - 내가 다시 `flutter build ipa`를 돌릴 필요는 없다. 아카이브는 이미 있다

#### 풀렸다. IPA가 나왔다 (11-26 00:10)

**① 서명은 Xcode가 고쳤다.** 사용자가 Apple ID를 넣고 Organizer에서 Distribute를
눌렀더니, Xcode가 Store 프로파일을 새로 만들었다(배포 로그
`IDEDistributionProvisioning.log`):
`iOS Team Store Provisioning Profile: com.bull.parrokit`,
UUID `44f759e3-d10b-4621-b758-9a3217a20815`, 만료 **2027-11-01** — 새 KR 인증서와
같다. 위에 적은 '옛 인증서를 물고 있다'가 이것으로 사라졌다.

**② 그런데 Organizer가 IPA를 만들다 죽었다. 까닭은 rsync다.**
```
rsync: on remote machine: --extended-attributes: unknown option
rsync error: syntax or usage error (code 1) [server=3.4.1]
Step "IDEDistributionCreateIPAStep" failed with error "Copy failed"
```
- `/opt/local/bin/rsync`(MacPorts) **3.4.1**이 PATH에서 먼저 잡힌다
- `/usr/bin/rsync`는 애플 `openrsync`(protocol 29)
- Xcode가 애플 rsync를 `-E`로 부르면 짝이 될 rsync를 PATH에서 찾는데 MacPorts
  3.4.1을 집고, 그쪽은 `--extended-attributes`를 모른다. 로그의 `[server=3.4.1]`이
  그 증거다. **서명과 아무 상관이 없다**
- 업로드는 시작도 안 했다. 올라간 것은 없다

**③ PATH를 씻고 기존 아카이브에서 IPA만 뽑았다.** 다시 빌드하지 않았다.
```
env PATH=/usr/bin:/bin:/usr/sbin:/sbin xcodebuild -exportArchive \
  -archivePath build/ios/archive/Runner.xcarchive \
  -exportOptionsPlist <scratchpad>/ExportOptions.plist \
  -exportPath build/ios/ipa -allowProvisioningUpdates
```
`method`는 `app-store-connect`, `signingStyle`은 `automatic`. 결과
**`** EXPORT SUCCEEDED **`**.

- `build/ios/ipa/parrokit.ipa` — 122MB
- 버전 2.0.0, 빌드 130
- 박힌 프로파일이 위 ①의 새 프로파일이다(UUID로 맞춰 봤다)

**올렸다 (11-26 00:18).** `Uploaded with warnings`. 경고는 하나이고 지금은 넘어간다:

> SDK version issue. This app was built with the iOS 26.4 SDK. Starting April 2027,
> iOS and iPadOS apps must be built with the iOS 27 SDK or later, included in
> Xcode 27 or later, in order to be uploaded to App Store Connect or submitted
> for distribution.

- **지금 심사에는 영향이 없다.** 2027년 4월부터 iOS 27 SDK가 필요하다는 예고다.
  그때까지 Xcode 27로 올리면 된다. 지금 Xcode는 26.4다
- 00:20에 ASC TestFlight 목록을 봤을 때는 아직 안 떴다. 애플 처리에 10~30분 걸린다

#### 이 맥에서 Organizer가 죽는 까닭 (다음에 또 겪지 않게)

- `/opt/local/bin`(MacPorts)이 셸 PATH에 남아 있고 그 안에 rsync 3.4.1이 있다
- 시스템 PATH(`/etc/paths`, `/etc/paths.d/`, `launchctl`)에는 `/opt/local/bin`이
  **없다.** 그래서 Dock이나 Finder로 띄운 Xcode는 멀쩡하고, **터미널에서 띄운
  Xcode만** 그 PATH를 물려받아 죽는다
- MacPorts 자체는 이미 깨져 있다. `port`를 부르면 `OS platform mismatch`다.
  안 쓰는데 경로만 남은 상태다. 셸 설정에서 `/opt/local/bin`을 빼면 깔끔하다.
  급하지는 않다
- `/opt/anaconda3/bin`(conda)과는 **다른 것이다.** conda에는 rsync가 없다


### 4. 업데이트 심사에서 걸릴 수 있는 것

- **Paywall에 자동 갱신이라는 말이 없다**(11-25, 실기기 사진으로 봤다). 애플 3.1.2는
  구독 화면에 이름·기간·값과 약관·개인정보 링크를 요구하는데 **그 넷은 다 있다.**
  다만 '자동으로 갱신된다'는 말은 "언제든 바꾸거나 해지할 수 있어요"뿐이라 직접적이지
  않다. 스토어 구매 시트가 갱신 조건을 보여 주므로 반드시 걸리는 것은 아니지만,
  한 줄 넣어 두면 싸게 막는다
  - **사용자가 정했다(11-25): 넣지 않고 그냥 올린다.** 다시 꺼내지 않는다. 반려되면
    그때 RevenueCat 대시보드에서 Paywall 글귀만 고치면 된다(앱 빌드는 안 바꾼다)
  - **정정(반복 40)**: 아래는 **Notion 새 약관(12-01 시행)** 이야기다.
    **지금 시행 중인 Vercel 약관에는 구독 조항이 아예 없다**(2-4번). 12-01 전에
    내보내면 이 받침이 사라진다
  - 반복 10에서 받친 것: **약관 제6조 3항에 자동 갱신 고지가 있다.** "구독은 이용자가
    해지하지 않는 한 각 스토어의 정책에 따라 자동으로 갱신되며, 갱신 요금은 갱신일에
    스토어 계정으로 청구됩니다." Paywall 아래에 약관 링크가 있으니 **그 글이 닿는
    자리에 있다.** 반려 위험이 생각보다 낮다는 뜻이다

- **(반복 62에서 고쳤다, 배포 필요) 차단해도 그 사람의 댓글 알림은 그대로 왔다**
  - 차단하면 앱 화면에서는 글과 댓글이 가려진다(`_blockedUserIds`로 거른다. 글 목록,
    댓글 목록, 투표 화면 모두 거르는 것을 반복 62에서 확인했다)
  - **그런데 알림은 그것을 몰랐다.** `onCommunityCommentCreated`가 차단 목록을 보지 않아,
    차단한 사람이 내 글에 댓글을 달면 **알림 문서가 쌓이고 FCM 푸시까지 갔다**
  - 가려 놓고 계속 울리면 차단이 반쪽이다. 애플 1.2가 요구하는 "괴롭히는 사람을 막는 수단"에
    걸릴 수 있고, 무엇보다 사용자가 괴롭힘을 못 끊는다
  - 고친 것: 알림을 저장·발송하기 **직전에** 받는 사람 문서의 `blockedUserIds`를 읽어
    글쓴이가 들어 있으면 **건너뛴다**. 판단은 순수 함수 `blocksActor`로 갈라 두어
    Firebase 없이 시험한다(`communityBlock.ts`, 시험 5개)
  - 못 읽으면 **알리는 쪽**으로 둔다. 알림을 잃는 쪽이 더 나쁘고 그 읽기는 거의 실패하지 않는다
  - **배포가 필요하다.** 위 '배포 필요'에 적었다
- **(반복 63) 둘러보기(공유 문장)에는 신고 길이 없다. 차단은 고쳤다**
  - 커뮤니티(게시판·질문·투표)에는 신고 시트가 붙어 있다
    (`board_options_handler.dart`·`question_view_screen.dart`·`vote_view_screen.dart`)
  - **둘러보기에는 없다.** 공유 문장 카드와 상세 시트에 신고·차단을 여는 길이
    하나도 없다(`open_shared_sentences.dart`·`trending_sentences_preview.dart`를 훑었다)
  - 둘러보기도 **남이 올린 글이 보이는 자리**다. 애플 1.2는 UGC가 보이는 곳마다
    신고 수단을 요구한다. 커뮤니티만 갖춘 셈이다
  - **차단은 반복 63에서 고쳤다**(아래). 신고 단추는 **새 화면 작업**이라 6차에서 하지 않는다.
    다음 판 거리로 적어 둔다
- **UGC 콘텐츠 필터가 없다.** 신고(`community_report_actions.dart`)와
  차단(`block_user_usecase.dart`)은 있는데, 애플 1.2는 **거르는 수단**을 따로 요구한다.
  `functions/src/`에 금칙어를 거르는 코드가 없고 글이 그대로 올라간다.
  - 다만 **이미 통과해서 나가 있다.** 반드시 걸린다고는 할 수 없고, 다음 업데이트에서
    지적되면 그때 막힌다는 정도로 본다. 서버에 게시글 생성 트리거 하나면 된다
  - 정정(11-25): 결제 화면의 약관·개인정보 링크는 **있다.** Flutter 소스에 없어서 없다고
    적었다가 RevenueCat 페이월을 직접 열어 확인했다 — 두 페이월 모두 아래에
    "이용 약관 · 개인정보 처리방침 · 구매 복원"이 있다

### 5. 돈이 새거나 신뢰를 잃는 것

반복 1에서 코드를 읽고 셋으로 갈랐다. **대면 CS로 메울 수 있는 것과 없는 것이 다르다.**

- **(작다) 첫 결제 웹훅을 놓쳐도 구독 단계는 살아 있다.** `subscription_provider.dart`가
  서버 문서에 `subscription` 칸이 아예 없으면 `_serverLoaded = false`로 두고 RevenueCat
  SDK의 entitlement를 쓴다(`resolveSubscription`: 가짜 > 서버 > RevenueCat > 무료).
  그래서 **기능은 열린다.** 빠지는 것은 그달 패롯 몫뿐이고, 손으로 넣어 주면 끝난다
- **(크다) 서버가 한 번이라도 적은 뒤에 놓치면 돈 낸 사람이 잠긴다.** `subscription` 칸이
  있으면 서버가 이긴다. `EXPIRATION`으로 `expired`가 적힌 뒤 재구독 웹훅을 놓치면
  RevenueCat으로 떨어지지 않고 **무료로 보인다.** 다음 웹훅은 한 달 뒤다.
  대면 CS로도 Firestore를 손으로 고쳐야 풀린다
  - **반복 9에서 고치려다 멈췄다. 이것은 실수가 아니라 5차의 결정이다.**
    `subscription_state.dart`의 주석이 "서버가 '무료'라고 적어 둔 것도 서버의
    판단이므로 그대로 따른다"고 적고 있고, 시험에도 그 이름이 박혀 있다
    (`subscription_state_test.dart`의 '서버가 무료라고 해도 그대로 따른다')
  - 뒤집으면 **값을 치르는 쪽이 바뀔 뿐**이라 사용자가 정할 일이다. 안건에 적었다
- **(고쳤다, 배포 필요) 지급이 실패하면 그 기간 몫이 영구히 사라졌다.**
  `subscriptionEvent.ts`가 `grantSubscriptionParrots`의 예외를 `console.error`로 삼키고
  `200 ok`를 돌려줬다. RevenueCat이 다시 보내지 않고, 설령 다시 보내도
  `shouldSkipEvent`가 `lastEventId`로 걸러 `saveApplied = false`가 되고, 지급은
  `saveApplied`일 때만 돌아서 **재시도 길이 막혀 있었다.** 주석은 "다음 이벤트에서
  같은 키로 다시 시도된다"고 적혀 있었는데, 그 다음 이벤트는 한 달 뒤 `RENEWAL`이고
  그때는 `periodEnd`가 달라 장부 키도 달랐다. 아무도 모른다
  - 반복 2에서 고쳤다. `skipReasonFor`가 `same-event`와 `stale`을 가른다. 같은
    이벤트가 다시 온 것은 상태를 안 덮고 **지급만 다시 돌리고**, 늦게 온 옛 이벤트는
    둘 다 하지 않는다. 지급이 실패하면 `500`을 돌려 RevenueCat이 다시 보내게 한다
  - 두 번 들어갈 걱정은 없다: 장부 키가 `sub_grant_{tier}_{periodEnd}`와
    `sub_expire_{periodEnd}`로 이벤트 id와 무관하게 멱등이다(`subscriptionGrant.ts`)
  - 덤으로 실패가 RevenueCat 대시보드의 재전송 기록에 남아, 아래 '웹훅 실패 알림'도
    반쯤 풀린다
#### (반복 11에서 쟀다) 장부 멱등과 환불 회수는 멀쩡하다

`round6-loop.md`가 돈 항목에서 콕 집은 둘을 확인했다. **둘 다 문제없다. 고칠 것 없다.**

- **'장부의 멱등 키가 모든 지급 길에 붙어 있는지'** — 붙어 있다. `applyLedger`를 부르는
  자리 열셋이 모두 키를 넘긴다: `ad_{transactionId}`, `caption_{requestId}`(와 `_refund`),
  `coin_purchase_{eventId}`, `coin_refund_{eventId}`, `tts_{requestId}`(와 `_refund`),
  `video_{generationId}`(와 `_refund`), `example_credits_{requestId}`,
  `assist_credits_{requestId}`, `levelRewardKey(...)`, `practice_reward_{requestId}`,
  `sub_grant_{tier}_{periodEnd}`, `sub_expire_{periodEnd}`, `exchange_{requestId}`
- 커뮤니티 질문 셋은 `applyLedger` 대신 트랜잭션 안의 `writeWallet`을 쓰는데 **거기도
  키가 있고 `ledgerExists`로 한 번 더 막는다**
  - 채택 보상: `accept_{postId}` + `ledgerExists` 검사
  - 만료 환불: `question_expired_{postId}` + `ledgerExists` 검사
  - 질문 등록(차감): `question_{postId}`. `postId`를 **앱이 정해서 보내고**
    서버가 `existing.exists`면 `already-exists`로 막는다
    - **정정(반복 55): "다시 눌러도 두 번 안 깎인다"는 틀렸다.** 앱이 등록을 누를 때마다
      **새 postId를 만들었다**(`AddQuestionUseCase`가 `generatePostId()`를 불렀다).
      그러면 키가 매번 달라져 서버의 멱등 장치가 아무 일도 안 한다 — **환전과 똑같은 꼴**이다.
      반복 55에서 고쳤다
- **'환불 회수가 잔액보다 많을 때'** — 음수로 안 간다.
  `coinGrant.ts`의 `revokeRefundedParrots`가
  `take = Math.min(refund.coins, Math.max(0, own))`로 자르고, 모자라면
  `[CoinRefund] partial revoke ...`를 남긴다. 약관 제7조 3항 '회수 가능한 범위에서
  차감합니다'와 맞는다. 구독 몫(`subParrots`)은 건드리지 않는다(`subFirst: false`)

#### (반복 17에서 찾았다) 올리기를 끝냈다고 안 알리면 저장 한도를 비켜 간다

**돈이 새는 길이다.** 급하지는 않지만 막아 두는 값이 싸다.

- 한도 검사는 `r2SignUpload`가 `storageStatus(uid)`로 한다. 그 값은
  `users/{uid}.storage.usedBytes`, 즉 **기록된 숫자**다
  (`storageUsage.ts:230`). 실제 R2를 세지 않는다
- 그 숫자를 올리는 것은 `r2FinishUpload`뿐이다. **앱이 안 부르면 안 오른다**
- `r2PresignPut`은 `PutObjectCommand`에 `Bucket`·`Key`·`ContentType`만 넣는다
  (`r2Client.ts:320`). **`ContentLength`가 없다** — 신고한 크기와 실제 올리는
  크기가 달라도 된다
- 그래서 이렇게 된다
  1. `r2SignUpload`에 `size: 1`로 신고한다 → 한도 검사 통과
  2. 받은 주소로 **아무리 큰 파일이나** 올린다
  3. `r2FinishUpload`를 **안 부른다** → `usedBytes`는 그대로 0
  4. 1~3을 되풀이한다
- 막는 것: 로그인 계정이 있어야 하고(진짜 이메일 필요), 키가
  `users/{uid}/...` 아래여야 한다. App Check이 꺼져 있어 기기 확인은 없다
- **자막 입력 경로는 이 구멍이 없다.** `captionInputsFull`이 `r2List`로 **실제 목록**을
  세기 때문이다(`r2.ts:144`). 클립 경로만 기록된 숫자를 믿는다
- 고치는 길 둘. **둘 다 업로드 길을 건드려서 실제로 올려 봐야 한다. 그래서 안 고쳤다**
  1. `r2PresignPut`에 `ContentLength: size`를 넣어 서명한다. 신고한 크기와 다르면
     R2가 거절한다. **몇 줄이면 된다.** 대신 앱이 보내는 실제 크기와 1바이트라도
     다르면 올리기가 통째로 막힌다 — 돌고 있는 1.0.5도 같이 막힌다
  2. 예약 함수로 R2를 훑어 `usedBytes`를 실제 값으로 맞춘다. 틀은 이미 있다
     (`cleanupCaptionInputs`가 하루 한 번 돈다). 안 깨지지만 샌 뒤에 메운다
- 안건에 적었다

#### (반복 28에서 찾았다) 환전만 재시도 보호가 뚫려 있다

**서버는 막아 두었는데 앱이 그 막음을 못 쓰게 만든다.**

- 서버 `exchangeCurrency`는 장부 키를 `exchange_{requestId}`로 잡는다.
  같은 키면 두 번 반영하지 않는다(`applyLedger`가 트랜잭션 안에서 `ledgerExists`로 막음)
- 그런데 앱이 **부를 때마다 새 id를 만든다**:
  `firebase_user_service.dart:125` → `'requestId': const Uuid().v4()`
- 그래서 **재시도마다 키가 달라지고, 서버의 멱등 장치가 아무 일도 안 한다**
- 터지는 모양: 호출이 `shortCallTimeout`에 걸리면 **서버에서는 이미 바뀌었는데**
  앱에는 실패로 보인다. 사용자가 다시 누르면 **두 번 환전된다**
- 크기: 공짜 돈이 생기는 것은 아니다(자기 크래커를 자기 패롯으로 바꾸는 것).
  다만 **의도한 것의 두 배가 조용히 바뀐다.** 장부 키가 막으려던 바로 그 일이다
- **다른 길은 제대로 한다.** `example_credits.dart`는 id를 바깥에서 만들어 넘기고
  주석까지 달려 있다("다시 누르면 같은 requestId로 가서 두 번 깎이지").
  `assist_usage_section.dart:88`도 같다. **환전 하나만 다르다** — 빠뜨린 것으로 보인다
- 고치는 법: id를 **부르는 자리(사용자가 한 번 누른 그 일)에서 만들어** 넘기고,
  재시도할 때 같은 값을 다시 쓴다. `example_credits.dart`와 같은 꼴이면 된다
  - `user_provider.dart:311`의 `exchangeCurrency`가 id를 받아 `_userRepository`로
    넘기게 하고, `firebase_user_service.dart:125`의 `Uuid().v4()`를 지운다
- **고쳤다(반복 44).** `requestId`를 **화면에서 만들어** 아래로 넘긴다
  - `exchange_screen.dart`가 `_requestIdFor(금액, 방향)`으로 만든다. 금액이나 방향이
    같으면 **같은 id를 다시 쓰고**, 성공하면 비운다. 다른 환전이면 새로 만든다
  - `user_provider.dart` → `user_repository.dart` → `firebase_user_service.dart`로
    `requestId`를 꿰었다. 서비스 안의 `Uuid().v4()`는 지웠다
  - `example_credits.dart`가 하던 것과 **같은 꼴**이다
  - 규칙을 `ExchangeRequestId`(`more/domain/exchange_request_id.dart`)로 빼고
    **시험 다섯을 붙였다**(반복 45). 화면 안에 두면 시험이 안 걸려서 되돌아가기 쉽다
  - `flutter analyze` 깨끗, `flutter test` **2,039개 통과**
- **2.0.0(130)에는 안 들어간다.** 이미 올라갔다. 다음 판에 나간다
- 실제로 환전을 눌러 확인하지는 않았다. 누르면 사용자의 크래커가 진짜 바뀐다.
  **시간 초과 뒤 다시 누르는 상황**은 더더욱 못 만든다

- **웹훅 실패 알림이 없다.** 돈이 샜는지 알 길이 여전히 좁다. 위 셋 중 첫째는 사용자가
  말해 주고, 셋째는 이제 RevenueCat이 다시 보내니 혼자 메워진다. 남은 것은 둘째다 —
  **서버가 한 번 적은 뒤에 놓치면 사용자가 말해 줘야 안다**
  - **반쯤 풀렸다(반복 54).** 앱이 그 꼴을 알아보면 `AppLogger.e`로 적는다 →
    출시 빌드에서 **Crashlytics까지 올라간다**. 사용자가 말해 주기 전에 운영자가 안다
  - 재는 규칙은 `subscriptionLockedOut`(`subscription_state.dart`):
    **서버가 '구독 아님'이라 적었는데 스토어(RevenueCat)는 구독 중**일 때다
  - 화면 동작은 그대로다. 서버를 먼저 보는 것은 5차의 결정이고 뒤집지 않았다
  - **구매 복원으로는 안 풀린다는 것도 이번에 짚었다.** 복원은 RevenueCat 쪽만 고치고
    앱은 서버를 보기 때문이다. 게다가 복원 뒤 화면은 "복원했어요"라고 말한다
    (`subscription_actions.dart`가 RevenueCat의 entitlement만 본다)

### 6. (해결) 서버와 저장소가 어긋나 있다 — **어긋나 있지 않았다**

반복 1에서 쟀다. 5차 '배포 필요'에서 넘어온 여섯 커밋은 **전부 나가 있다.**
5차 기록이 11-24 배포를 모른 채 적은 것이다.

재는 법: `functions:list --json`의 `source.storageSource.generation`이 소스 zip을
올린 때(마이크로초)다. 커밋 시각과 맞대면 갈린다.

- 함수 36개 중 35개가 `11-24 14:03~14:12 UTC`(= 11-24 23:03~23:12 KST)에 올라갔다.
  `deleteAccount`만 `11-25 10:30 UTC`
- 넘어온 커밋은 11-13~11-17이라 그 배포에 다 들어갔다
  (`6d302cc7` 11-17, `93f105d1`·`465da9de` 11-15, `4bd8a2ea`·`c347a629`·`dbc34531` 11-13)
- `checkStorageQuota`도 실제로 배포돼 있다(5차 기록은 아니라고 했다)
- 배포 뒤에 `functions/`를 고친 커밋은 둘뿐이다
  - `ecd8cbfb`(11-24 14:18 UTC) — **커밋 시각만 배포보다 늦고 코드는 이미 나갔다.**
    로그로 갈랐다: 배포 전 11-24 13:04의 콜드 스타트는 20.0초(13:04:25 → 13:04:45),
    배포 뒤 14:23은 3.7초(14:23:35 → 14:23:39). 또 앱이 두드리는 `?warmup=1`이
    14:08·14:23에 들어왔는데 `bad-signature` 기록이 하나도 없다 — 배포본에
    warmup 길이 있다는 뜻이다(없으면 서명 없는 요청이라 반드시 남는다)
  - `3965cfab`(11-25) — `deleteAccount` 추가. 배포됨
- 소스가 내보내는 함수 이름 36개와 배포된 36개가 **정확히 같다.** 안 나간 함수도,
  소스에 없는 유령 함수도 없다
- '종료된 모델을 부를 가능성'도 없다. 앱은 아직 `gemini-2.5-flash`를 보내지만 챗봇은
  `targetModel`을 `vertexai/gemini-3.1-flash-lite`로 못박아 그 값을 무시하고, TTS는
  `pricing.ts`의 `GEMINI_TTS_LEGACY`가 종료된 id 셋을 3.8로 바꿔 부른다
- 확인 못 한 것: 배포된 zip을 내려받아 바이트로 맞대 보지는 않았다(`gcloud`가 없다).
  올린 때·해시 라벨·런타임 로그로 갈랐다

### 7. 켜야 하지만 아직 못 켜는 것

- **App Check이 꺼져 있다**(`functions/src/appCheck.ts`의 `ENFORCE_APP_CHECK = false`).
  앱에는 11-25에 넣었다(`firebase_app_check 0.4.9`). 순서상 **그 버전이 퍼진 뒤에만** 켤 수 있다.
  Firebase 콘솔의 App Check 모니터링에서 올바른 토큰 비율이 올라간 것을 보고 켠다.
  - 위험은 생각보다 작다: 비싼 호출이 전부 패롯으로 막혀 있고(`captionCost` → `applyLedger`),
    `firestore.rules`가 앱의 `parrots`·`crackers`·`subscription` 쓰기를 막고,
    익명 로그인이 없어 계정을 만들려면 진짜 이메일이 필요하다
  - 콘솔에서 iOS(App Attest/DeviceCheck)·Android(Play Integrity) 등록은 사용자가 해야 한다
  - 반복 9(11-26): **아직 켤 때가 아니다.** 2.0.0이 `Ready to Submit`일 뿐 심사도 안
    들어갔다. 지금 켜면 돌고 있는 1.0.5가 전부 막힌다. 2.0.0이 스토어에 올라가
    퍼진 뒤에 본다
  - **켜도 되는지 재는 법을 찾았다(반복 35).** 함수 로그에 그대로 찍힌다.
    `suggestSentenceInfo` 로그에서 본 것:
    ```
    W  Failed to validate AppCheck token. FirebaseAppCheckError: Decoding App Check
       token failed...
    W  {"verifications":{"auth":"VALID","app":"INVALID"}, ...}
    W  Allowing request with invalid AppCheck token because enforcement is disabled
    ```
    - **지금은 아무도 안 막힌다.** 마지막 줄이 그 증거다. 경고만 남고 요청은 지나간다
    - 이 경고는 **시뮬레이터 디버그 빌드**에서 나온 것이다. App Attest가 없으니
      당연하다. 실기기에서는 다르다
    - **켜기 전에 이 줄로 확인한다**: 실기기 트래픽에도 `app:"INVALID"`가 계속 찍히면
      켜면 안 된다. `app:"VALID"`가 자리 잡은 뒤에 켠다
    - 시뮬레이터를 켠 채로 보고 싶으면 Firebase 콘솔에 **디버그 토큰**을 등록해야
      한다. 안 하면 시뮬레이터 경고를 실기기 문제로 잘못 읽는다
- **로그인한 누구나 남의 `users` 문서를 통째로 읽는다**(반복 13에서 쟀다).
  **6차 보안 항목 가운데 가장 크다**
  - 규칙이 `match /users/{userId} { allow read: if request.auth != null; }`다.
    uid만 맞추면 되는 것이 아니라 **아무 로그인 계정이나 남의 문서를 읽는다.**
    쿼리도 막지 않아 `users` 컬렉션을 통째로 훑을 수 있다
  - 그 문서에 들어 있는 것(`user.dart`의 `toJson`과 `firebase_user_service.dart`):
    `email`, `fcmTokens`, `blockedUserIds`, `parrots`, `crackers`, `subParrots`,
    `subscription`, `displayName`, `photoUrl`, `unreadNotificationCount`
  - **이메일 주소와 푸시 토큰이 다른 사용자에게 그대로 보인다.** 누가 누구를
    차단했는지도 보인다
  - 왜 열어 뒀나: 커뮤니티가 글쓴이 닉네임을 얻으려고 `users`를
    `where(FieldPath.documentId, whereIn: chunk)`로 읽는다
    (`community_repository.dart:63`). 쓰는 것은 `displayName` 하나다
  - **고치면 돌고 있는 1.0.5가 깨진다.** 그 판도 같은 길로 닉네임을 읽으므로,
    읽기를 주인만으로 좁히면 **커뮤니티 글에 닉네임이 안 뜬다.** 11-25 규칙 배포와
    같은 덫이다
  - 제대로 고치려면 공개 프로필을 따로 둬야 한다(`profiles/{uid}`에 `displayName`과
    `photoUrl`만). 기존 사용자 몫을 한 번 채워 넣어야 하고 앱도 고쳐야 한다.
    **2.0.0에는 못 넣는다**(이미 올라갔다)
  - 안건에 적었다

- **클립 파일이 영구 공개 주소로 나간다**(반복 11에서 쟀다). 급하지는 않지만
  **방침에 적은 것과 다르다**
  - `r2SignUpload`·`r2FinishUpload`가 `publicUrl`(`https://pub-....r2.dev/...`)을
    돌려주고, 앱이 그걸 클립의 `downloadUrl`로 저장한다
    (`r2_storage_service.dart:111`). 재생도 그 주소로 한다.
    `r2SignDownload`(서명 주소)는 **저장된 주소가 없을 때만** 쓰는 옛길이다
  - `pub-<해시>.r2.dev`는 Cloudflare가 **공개 접근을 켠 버킷에만** 주는 주소다.
    로그인 없이 받아진다
  - **방침 제10조 5항**(← **Notion 새 방침**이다. 시행 중 Vercel 방침에는 이 항이 없다,
    반복 53)**은 "저장된 파일은 서명된 일회용 주소를 통해서만 접근 허용"이라고
    적고 있다. 지금은 사실이 아니다**
  - 다만 **주소를 찍어 맞히기는 사실상 불가능하다.** 키가
    `users/{uid}/clips/{remoteDocId}/video.mp4`인데 `remoteDocId`가 Firestore
    자동 id(무작위 20자)다. 클립 문서는 `firestore.rules`에서 주인만 읽는다
    (`match /namespaces/{ns}/clips/{clipId}`는 `request.auth.uid == userId`)
  - 남는 위험은 **주소가 한 번 새면 영원히 공개**라는 것이다. 만료가 없다
  - 고르는 길은 안건에 적었다
- **(반복 61에서 찾았다 / 반복 67에서 고쳤고 배포했다) 탈퇴해도 서버에 둔 클립이 남았다. 그 주소는 영구 공개다**
  - **2026-11-29에 고쳐서 14:36 KST에 배포했다.** `deleteAccount`가 Auth 계정을 지우기 **전에** R2의
    `users/{uid}/clips/`, `users/{uid}/content-studio/`, `caption-inputs/{uid}/`를
    나열해 지운다. 아래는 고치기 전에 적은 기록이다
  - **아직 안 지우는 것**: 공개 글 사진(`users/{uid}/posts/`)과 프로필 사진
    (`users/{uid}/profile_*`). 남아 있는 글이 그 주소를 박아 두고 있어
    (`post.authorAvatarUrl`) 지우면 남의 화면에서 사진이 깨진다. 최상위
    `sentences`·`words`도 그대로다. 둘 다 안건에 남겼다
  - `deleteAccount`(`functions/src/accountDelete.ts`)가 지우는 것은 셋이다:
    닉네임 선점, `users/{uid}` 문서와 **그 아래 전부**(`recursiveDelete`), Auth 계정
  - **R2는 손대지 않는다.** 클립 영상·썸네일·`metadata.json`이
    `users/{uid}/clips/{remoteDocId}/…`에 그대로 남는다
  - 더 나쁜 것: 그 파일 주소가 **만료 없는 공개 주소**다(반복 11).
    문서가 지워져 **앱은 그 파일이 있다는 것도 모르는데**, 주소를 아는 사람은 계속 받을 수 있다
  - `users/{uid}/storage_objects`는 `recursiveDelete`가 지우므로 **센 값만 사라진다.**
    실제 바이트는 남고, 아무도 그 고아 파일을 세지 않는다
  - 치우는 예약 함수도 없다. `onSchedule`은 셋뿐이고(투표 종료, 질문 만료 환불,
    자막 원본 청소) **자막 원본 청소는 `caption-inputs/`만** 본다
  - 같이 남는 것: 최상위 `sentences`·`words`의 내 문서들(`ownerId`가 탈퇴한 uid다).
    공개로 공유한 문장은 **둘러보기에 글쓴이 이름까지 그대로 남는다**
  - 앱 쪽에서 먼저 지우지도 않는다. `UserRepository.deleteAccount`는 서버 콜러블을 부르고
    로그아웃·캐시 비우기만 한다
  - **왜 급한가**: 방침이 "회원가입 정보: 회원 탈퇴 시 즉시 삭제", 제7조가 "불필요하게
    되었을 때 지체 없이 파기"라고 적고 있다. 애플 5.1.1(v)도 앱에서 계정을 지울 수 있고
    **그 데이터가 실제로 지워질 것**을 요구한다. 심사에서 물으면 "지워진다"가 사실이어야 한다
  - (여기까지가 고치기 전 기록이다)
- **R2 API 토큰을 아직 안 바꿨다.** 원래 값이 채팅에 한 번 노출됐다
  - 반복 9에서 다시 쟀다(11-26). `functions:list --json`의 시크릿 버전이
    `R2_ACCESS_KEY_ID @v1`, `R2_SECRET_ACCESS_KEY @v1`로 그대로다. **아직 안 바뀌었다.**
    바꾸면 `@v2`가 된다
  - 참고로 `ELEVENLABS_API_KEY`는 이미 `@v2`다. 다른 키는 다 `@v1`이다

### 8. (거의 해결) 오류 로그가 Crashlytics에 안 간다 — **대부분 틀린 걱정이었다**

반복 7에서 26곳을 하나씩 봤다. **오류 길은 이미 거의 다 올라간다.**

- `AppLogger.e`가 출시 빌드에서 `FirebaseCrashlytics.recordError`를 부른다.
  지금 **`.e`를 부르는 자리가 118곳**이다. 오류 보고가 없는 상태가 아니다
- 남은 `debugPrint` 26곳은 **오류가 아니라 흔적**이다. Crashlytics에 보내면 안 되는
  것들이다
  - `chat_bot_provider.dart` — 흔적 7곳. **catch는 이미 `AppLogger.e`다**
  - `ai_chat_repository_impl.dart:39` — catch에서 찍지만 바로 `rethrow`하고,
    받는 쪽(provider)이 `AppLogger.e`로 올린다. **같은 오류가 이미 올라간다**
  - `chat_bot_sheet.dart` 7곳, `phrase_recognizer.dart` 5곳 — 화면·STT 흔적.
    `phrase_recognizer`의 오류 둘은 이미 `AppLogger.w`다
  - 나머지(`cloud_sentence_assist`·`practice_log`·`community_image_service`·
    `apple_sso_service`) — 성공 흔적이거나, 이미 바꾼 자리에 남은 주석이다
- 그래서 **Crashlytics 때문에 바꿔 끼울 일은 없다**
  - **정정(반복 50)**: 위 한 줄은 "`debugPrint`를 `AppLogger`로 바꿔 끼울 일이 없다.
    바꾸면 Crashlytics에 흔적만 쌓인다"라고 적혀 있었다. **뒷말이 틀렸다.**
    Crashlytics로 가는 것은 `AppLogger.e`뿐이다(`app_logger.dart`). `.d`와 `.w`는
    가지 않는다
  - 그래서 **다른 까닭으로 바꿨다**(사용자가 시킨 리팩터링, 위 '바뀐 것' 반복 47).
    `debugPrint`는 **출시 빌드에서도 기기 로그에 찍힌다**(덮어쓰는 곳이 없음을 확인했다).
    그중 `chat_bot_provider.dart`가 사용자가 챗봇에 친 글을, `phrase_recognizer.dart`와
    `practice_log.dart`가 인식된 말을 남기고 있었다. CLAUDE.md의 최소 규칙(민감한 사용자
    데이터를 로그에 남기지 않는다)에 걸린다
  - 24곳을 `AppLogger.d`로(챗봇 전송 실패 한 곳만 `.w`) 바꿨다. **Crashlytics에는
    아무것도 더 쌓이지 않는다.** 출시 빌드에서는 아예 찍히지 않는다
- **진짜 남은 물음은 따로다**: `AppLogger.w`는 Crashlytics로 안 간다. `.w` 75곳 중
  42곳이 '실패·오류·못'을 말한다. 그중 무엇을 `.e`로 올릴지는 **판단이고 취향이다**.
  STT 오류처럼 사용자 탓이 흔한 것까지 올리면 잡음이 된다. 출시를 막지 않으므로
  안건으로 넘긴다

---

## 배포 필요 (사용자가 직접)

**지금은 없다.** 셋 다 2026-11-29에 나갔다. 사용자가 시켰다.

- **(반복 68, 배포 완료) 주인이 사라진 R2 파일을 치우는 예약 함수.**
  `cleanupOrphanUserObjects`를 **새로 만들어** 냈다. `Deploy complete!`,
  `functions[cleanupOrphanUserObjects(us-central1)] Successful create operation.`
  - 잰 값: `gcfv2`, us-central1, `availableMemoryMb: 512`, `timeoutSeconds: 540`,
    시크릿 `R2_ACCESS_KEY_ID`·`R2_SECRET_ACCESS_KEY` 둘 다 붙었다
  - 배포 중에 `cloudscheduler.googleapis.com`을 켰다
  - **확인 못 한 것: Cloud Scheduler 작업 자체는 못 읽었다.** 이 맥에 `gcloud`가 없고
    `functions:list --json`은 `scheduleTrigger`를 아예 안 준다(기존 예약 함수도 안 보인다).
    **04:30 KST에 돌았는지는 내일 로그로 확인해야 한다** — `cleanupCaptionInputs`를
    04:00에 확인했던 것과 같은 방법이다

**그 전에 낸 둘** — 2026-11-29 14:36 KST(05:36 UTC)에 나갔다. 사용자가 시켰다.

- **(반복 62·67, 배포 완료)** `deleteAccount`와 `onCommunityCommentCreated`를 한 번에 냈다.
  `Deploy complete!`, 둘 다 `Successful update operation.`
  - `deleteAccount`: `deleteaccount-00002-wap`, `state: ACTIVE`,
    `updateTime 2026-11-29T05:36:37Z`, `timeoutSeconds: 300`, `availableMemory: 512Mi`,
    `secretEnvironmentVariables`에 `R2_ACCESS_KEY_ID`·`R2_SECRET_ACCESS_KEY` 둘 다
    붙었다(둘 다 `version: 1`). 새 인스턴스가 떠서 시작 검사를 통과했다
    (`Default STARTUP TCP probe succeeded`) — 모듈 불러오기에서 안 터졌다는 뜻이다
  - `onCommunityCommentCreated`: v1, asia-northeast3, `updateTime 2026-11-29T05:36:35Z`
  - 배포 전 확인: `npm run build` 통과, `npm run lint` 오류 0(경고 7은 전부터 있던 `any`),
    `npm run test:all` 203개 전부 통과, 컴파일 결과(`functions/lib/accountDelete.js`)에
    `r2DeletePrefix`·`r2_orphans`·`clips/`가 실제로 들어 있는지 `grep`으로 봤다
  - **아직 확인 못 한 것: 실제로 탈퇴를 눌러 R2에서 지워지는 것은 못 봤다.**
    로그에 `deleteAccount` 호출은 여전히 0건이다. 돈다는 것만 확인했고 지운다는 것은
    확인하지 못했다
  - **곁딸린 것**: 이제 `deleteAccount`도 R2 키를 들고 있다. 토큰을 바꿀 때(7번 항목,
    아직 `@v1`이다) **이 함수까지 다시 배포해야** 새 버전을 쓴다. 시크릿이 `version: 1`로
    박혀 있다
- `onSubscriptionEvent`는 11-25 14:16 UTC에 나갔다(반복 2, 사용자가 지금 배포하라고 했다)

---

## 바뀐 것 (6차)

- **반복 1**: 5번 '서버와 저장소가 어긋나 있다'가 틀린 기록임을 재서 지웠다.
  코드는 안 고쳤고 배포할 것도 없다
- **반복 2**: 구독 지급이 실패해도 다시 시도되게 했다(`functions/src/subscriptionEvent.ts`,
  `159557b9`). **배포 완료** — 11-25 14:16 UTC

- **반복 47**: 리팩터링 묶음을 `dev`에 합쳤다(`9e2a3665`..`faa763af`, 앞으로 감기).
  배포할 것은 없다 — 앱 코드이고 빌드 130에는 안 들어간다. 자세한 것은
  `.claude/refactor-notes.md`(이제 `dev`에 있다)
  - 앱이 옛 `coins` 칸을 고쳐 쓰지 않게 했다. 11-25 규칙이 막아서 permission-denied만
    던졌고, 옛 칸이 남은 문서는 읽기까지 실패했다(이메일 로그인·차단 목록·커뮤니티 작성자)
  - 출시 빌드에서도 찍히던 `debugPrint` 24곳을 `AppLogger`로 바꿨다. 챗봇에 친 글과
    따라 말하기에서 인식된 말이 기기 로그에 남고 있었다
  - 장부용 요청 id 만들기를 `newLedgerRequestId` 한 곳으로 모았다
  - `main`에서 닿지 않는 파일 25개(1,886줄)와 그 파일만 보던 테스트를 지웠다.
    '결제 화면이 스스로 패롯을 넣지 않는다'는 검사가 지운 옛 화면만 지키고 있어서
    지금 결제를 여는 파일을 보도록 옮겼다
  - 버전은 `2.0.0+130` 그대로. `flutter analyze` 깨끗, 테스트 2,037개 통과.
    **기기에서는 돌려 보지 않았다**

- **반복 48**: Drive로 옮기다 엎어지면 이번에 만든 Drive 폴더를 지운다
  (`clip_migration_repository_impl.dart`). 앱 코드라 배포할 것 없다.
  빌드 130에는 안 들어간다

- **반복 49**: 기기 캐시가 다른 계정 것이면 쓰지 않게 했다(`app_user_merge.dart`).
  앱 코드라 배포할 것 없다. 빌드 130에는 안 들어간다

### 6차 직전(11-25)에 한 것 — 5차 파일에는 안 적혔다

- **탈퇴를 서버가 끝까지 한다**(`3965cfab`, 배포됨). 앱이 ①문서 → ②Auth 순으로 지워서
  ②가 `requires-recent-login`으로 거절되면 **문서는 없고 계정은 살아 있는** 상태가 남았다.
  새 콜러블 `deleteAccount`가 Admin SDK로 닉네임 → 문서·하위 컬렉션 → **Auth 맨 마지막** 순으로
  지운다. 중간에 끊겨도 계정이 남아 다시 부르면 이어서 끝낸다. 재로그인 가드는 지웠다
- **App Check을 앱에 넣었다**(`46f1e49b`). 서버 스위치는 false 그대로
- **`initUserDocument`가 있는 문서를 건드리지 않는다**. merge set이라 네트워크가 잠깐 끊긴 것도
  '문서 없음'으로 보고 `parrots`·차단 목록·`fcmTokens`를 날렸다
- **`firestore.rules`에서 서버 전용 칸을 막았다**(배포됨)
- **문장·단어 불러오기가 엉뚱한 파일을 가린다**(커밋 전). 못 읽는 세 갈래가 모두 `(0,0)`을
  돌려줘서 중복 파일과 똑같이 "새로 들어온 문장과 단어는 없어요."가 떴다
- **백업 불러오기가 0개일 때도 말한다**(커밋 전)
- 앱 아이콘·스플래시·로그인 로고를 새 그림으로 바꿨다(커밋 전). 페이월 둘은 RevenueCat에
  배포 완료

---

## 안건 (사용자가 정할 것)

- **유료로 낼지, 무료로 먼저 낼지.** 사업자등록과 묶인 문제다. 무료면 구독·충전을 숨기고
  내면 되고, 유료면 사업자 정보가 먼저다
- **1.0.5가 막혀 있는 동안 어떻게 할지**(반복 4). 셋 중 하나다
  1. 그냥 둔다. 2.0.0이 나가면 풀린다. **사용자가 정했다(11-25). 다시 꺼내지 않는다**
  2. 규칙을 잠깐 푼다. 앱이 자기 패롯을 올리는 구멍이 다시 열린다
  3. 1.0.5 사용자에게 업데이트하라고 알린다(FCM이 있으나 옛 판이 받는지 확인 안 했다)
- **저장 한도를 비켜 가는 길을 어떻게 막을지**(반복 17). `r2FinishUpload`를 안 부르면
  `usedBytes`가 안 오르고, presigned PUT에 크기 제한이 없어 아무리 큰 파일이나 올라간다
  1. **서명에 `ContentLength`를 넣는다**: 몇 줄. 대신 앱이 보내는 크기와 다르면
     올리기가 막힌다. **1.0.5도 같이 막힌다.** 실제 업로드로 확인한 뒤에 내야 한다
  2. **예약 대사**: 하루 한 번 R2를 훑어 `usedBytes`를 맞춘다. 안 깨지지만 샌 뒤에 메운다
  - 2번이 안전하고, 1번이 근본이다. 둘 다 해도 된다
- **(절반 끝남) 탈퇴할 때 남는 나머지를 어떻게 할지**(반복 61·67).
  **클립·생성 영상·자막 원본은 2026-11-29에 지우게 해서 배포했다**(반복 67).
  남은 것 셋을 정해야 한다
  1. **공개 글 사진(`users/{uid}/posts/`)과 프로필 사진(`users/{uid}/profile_*`)**.
     지우면 방침·애플 5.1.1(v)과 맞지만, 남아 있는 글이 그 주소를 박아 두고 있어
     (`post.authorAvatarUrl`) **남의 화면에서 사진이 깨진다.** 글까지 지우거나
     글쓴이를 익명으로 바꾸는 것과 같이 정해야 한다
  2. **최상위 `sentences`·`words`의 내 문서**. `ownerId`가 탈퇴한 uid로 남고,
     공개로 공유한 문장은 둘러보기에 **글쓴이 이름까지 그대로** 보인다
  3. ~~고아 파일을 치우는 예약 함수~~ — **반복 68에서 만들어 배포했다.**
     `cleanupOrphanUserObjects`(`functions/src/r2Orphans.ts`)가 매일 04:30 KST에
     돈다. 1.0.5로 탈퇴한 사람의 파일과 반복 67의 삭제가 터져 남은 것을 같이 치운다
- **백업 zip에 다른 계정 진도가 섞이는 것을 어떻게 할지**(반복 50). `exportProgress`가
  기기에 있는 모든 계정의 진도 키를 담는다. 한 기기를 둘이 나눠 쓰면 남의 연습 기록이
  백업에 실린다
  1. **지금 계정 것만 담는다**: 몇 줄. 대신 계정을 바꿔 쓴 사람은 옛 계정 진도가
     백업에서 빠진다
  2. **그냥 둔다**: 혼자 두 계정을 쓰는 경우라면 제 데이터다. 화면에 남의 것이 보이지는 않는다
- **`users` 문서를 아무나 읽는 것을 어떻게 막을지**(반복 13). 이메일과 푸시 토큰이
  다른 사용자에게 보인다. 급하지만 **지금 규칙만 조이면 1.0.5 커뮤니티가 깨진다**
  1. **공개 프로필을 따로 둔다**: `profiles/{uid}`에 `displayName`·`photoUrl`만 두고
     거기만 열어 준다. `users` 읽기는 주인만. 서버 트리거로 기존 사용자 몫을 한 번
     채우고, 앱이 그쪽을 보게 고친다. **제대로 된 길이지만 2.0.0에는 못 넣는다**
  2. **2.0.0이 퍼진 뒤에 조인다**: 2.0.0에 `profiles`를 읽는 코드를 먼저 넣고, 퍼진
     다음 규칙을 조인다. App Check과 같은 순서다. 지금 2.0.0은 이미 올라가서
     **다음 판(2.0.1)에 넣어야 한다**
  3. **민감한 칸을 `users` 밖으로 뺀다**: `email`·`fcmTokens`를 하위 컬렉션으로
     옮기고 거기만 주인으로 막는다. 규칙은 그대로 둬도 된다
     - **정정(반복 14): 이것도 그냥은 1.0.5를 깬다.** 그 판이 `fcmTokens`를
       `users/{uid}`에 직접 쓴다(`arrayUnion`, 규칙에 안 막혀 있어 지금도 쓴다).
       서버가 새 자리만 읽으면 **1.0.5 사용자에게 알림이 안 간다**
     - 그래서 서버가 **두 자리를 다 읽어야 한다**(`communityNotifications.ts:280`).
       1.0.5가 사라질 때까지 그대로 둔다. 그래도 세 길 중 제일 덜 깨진다
- **클립 파일 공개 주소를 어떻게 할지**(반복 12). 지금은 영구 공개 주소로 나가는데
  방침에는 서명 주소로만 준다고 적혀 있다. 둘 중 하나는 맞춰야 한다
  1. **방침 글을 실제에 맞춘다**: 제10조 5항을 "추측하기 어려운 주소로 저장하고,
    옛 파일은 서명 주소로 준다"처럼 고친다. **거의 공짜다**
  2. **재생도 서명 주소로 바꾼다**: 앱이 `downloadUrl` 대신 늘 `r2SignDownload`를
    부르게 한다. 방침이 맞아떨어지고 주소가 새도 만료된다. 대신 **재생 때마다 함수를
    한 번 더 부르고**, 저장해 둔 `downloadUrl`을 쓰는 자리를 다 고쳐야 한다
  - 지금 당장 뚫린 것은 아니다. 주소를 맞히기는 사실상 불가능하다
- **웹훅을 놓쳐 잠긴 사람을 어떻게 풀지**(반복 9). 지금은 서버가 적어 둔 값이 늘 이긴다.
  5차의 결정이고 시험에도 박혀 있다. 뒤집으면 값을 치르는 쪽이 바뀐다
  1. **그대로 둔다(지금)**: 서버가 끊겼다고 적으면 RevenueCat이 살아 있어도 무료로
     본다. 웹훅 하나를 놓치면 **돈 낸 사람이 한 달까지 잠긴다**
  2. **RevenueCat이 살아 있으면 열어 준다**: `resolveSubscription`에서 서버가
     `isActive`가 아닐 때 RevenueCat을 본다. 다섯 줄이면 된다. 대신 RevenueCat SDK의
     캐시가 낡았으면 **끝난 구독이 잠깐 더 열려 있을 수 있다**(entitlement는 애플
     영수증에서 오므로 사용자가 꾸밀 수 있는 값은 아니다)
  3. **새 쪽을 믿는다**: RevenueCat의 마지막 구매 시각이 서버의 `lastEventAtMs`보다
     나중이면 RevenueCat을 본다. 제일 정확하지만 앱에 날짜를 끌어와야 해서 손이 더 든다
  - 지금 앱은 `subscriptionFromEntitlements`가 entitlement 이름만 받아서 3번은 바로
    안 된다
- **`AppLogger.w` 가운데 무엇을 `.e`로 올릴지**(반복 7). `.w`는 Crashlytics에 안 간다.
  `.w` 75곳 중 42곳이 실패를 말한다. 전부 올리면 사용자 탓이 흔한 것(STT 오류 등)까지
  쌓여 잡음이 된다. 출시를 막지는 않는다
- ~~**지급을 서버로 옮길지**(5차 505에서 넘어옴)~~ — **이미 끝나 있었다(반복 68에서 쟀다).**
  이 안건에 "아직 유효한지 다시 확인해야 한다"고 적혀 있었다. 쟀고, 유효하지 않다
  - `grantPracticeReward`는 **서버 콜러블**이다(`functions/src/practiceReward.ts:164`).
    앱은 `lib/core/content/reward_service.dart:52`에서 그것을 부른다
  - 앱에 남은 직접 쓰기(`FirebaseUserService.addCrackers`,
    `lib/core/infrastructure/services/firebase/firebase_user_service.dart:97`)는
    **부르는 곳이 한 군데도 없다.** 죽은 코드다
    (`UserProvider.addCrackers` → `UserRepository.addCrackers` → 여기까지 사슬은
    있는데, `UserProvider.addCrackers`를 부르는 자리가 없다)
  - `firestore.rules`도 `crackers`·`parrots` 업데이트를 막고 있다(11-25 배포)
  - **치울 수 있는 죽은 코드이지만 앱 빌드가 필요하다.** 다음 판 거리다

---

# 진행 기록

## 반복 1 (2026-11-25 밤) — 끝

5번 '서버와 저장소가 어긋나 있다'를 쟀다. **어긋나 있지 않다.** 근거는 5번 항목에 적었다.

- 시작할 때 읽은 판이 한 판 전이었다(`0ef88f01`). 반복 중에 `29c18141`이 들어와
  '앱은 이미 나가 있다'로 전제가 바뀌었다. 그래서 1번 대신 5번을 쟀다
- 쓴 방법: `functions:list --json`의 `source.storageSource.generation`(소스 zip을 올린
  마이크로초)을 커밋 시각과 맞댔다. 애매한 `ecd8cbfb` 하나는 함수 로그의 콜드 스타트
  시간(20.0초 → 3.7초)과 `warmup` 요청에 `bad-signature`가 없는 것으로 갈랐다
- 결과: '막고 있는 것'에서 한 줄 빠졌다. '배포 필요'도 비었다
- 곁다리로 본 것: `functions:list --json`에 R2 시크릿이 `version: "1"`로 남아 있다.
  6번의 'R2 토큰 안 바꿨다'와 맞는다. 바꾸면 버전이 2가 된다
- 코드를 안 고쳤으니 `flutter analyze`·`flutter test`는 돌리지 않았다

## 반복 1 덧붙임 — 결제 대사를 셋으로 갈랐다

사용자가 "그냥 출시하고 어려운 건 대면 CS로" 한다고 해서, 대면 CS가 실제로 무엇을
덮는지 코드로 쟀다. 결과는 4번에 적었다. 요점은 **셋 중 하나는 사용자도 모른다**는
것이다(지급 실패를 삼키고 200을 돌려주는 길).

## 반복 2 (2026-11-25 밤) — 끝

4번의 **지급 실패 재시도 길**을 냈다. 고친 파일은 `functions/src/subscriptionEvent.ts`
하나다.

- `shouldSkipEvent`가 `true`/`false` 하나로 세 경우를 뭉쳐 있었다. `skipReasonFor`를
  새로 두고 `none`·`same-event`·`stale`로 가른다. `shouldSkipEvent`는 그 위에
  남겨 뒀다(다른 곳에서 쓴다)
- 지급은 `stale`이 아닐 때 돌린다. 같은 이벤트가 다시 와도 돌아간다
- 지급이 터지면 `console.error` 뒤에 `500`을 돌린다. RevenueCat이 다시 보낸다
- 트랜잭션이 바깥 변수에 적는 꼴이었는데, 그러면 타입이 `"none"`으로 좁혀져
  뒤의 비교가 `TS2367`로 막혔다. 결과를 돌려받는 꼴로 바꿨다
- 시험: `skipReasonFor`가 세 경우를 가르는 것과, 같은 이벤트의 `lastEventAtMs`가
  같은 시각일 때 `stale`로 새지 않는 것 둘을 뒀다
- 돌린 것: `npm run build` 통과, `npx eslint src/subscriptionEvent.ts` 아무 말 없음,
  `test:subscription` 26개·`test:subgrant` 14개·`test:subwallet` 7개(에뮬레이터) 전부 통과
- 돌리지 않은 것: `flutter analyze`·`flutter test`. Dart를 고치지 않았다
- 확인 못 한 것: 진짜 웹훅으로 재전송까지 돌려 보지는 않았다. 구독 상품이 없어
  실제 이벤트를 만들 수 없다. 멱등 키로 두 번 들어가지 않는 것은 `test:subwallet`의
  '같은 기간에 이벤트가 또 와도 한 번만 준다'가 받친다

## 반복 2 덧붙임 — onSubscriptionEvent를 배포했다

사용자가 "지금 배포한다"고 해서 하나만 내보냈다.
`deploy --only functions:onSubscriptionEvent`.

- CLI가 중간에 `HTTP Error: 409, unable to queue the operation`과
  `failed to update function`을 띄우고는 바로 `Successful update operation`과
  `Deploy complete!`를 적었다. **말이 엇갈려서 값으로 다시 쟀다**
- `functions:list --json`: 소스 올린 때 `11-25 14:16:31 UTC`(그 전은 11-24 14:04),
  해시 `22d91db1` → `033bfa5b`, `state: ACTIVE`, 메모리 512, 시크릿
  `REVENUECAT_WEBHOOK_SECRET@v1` 붙어 있다
- 함수 로그: `DEPLOYMENT_ROLLOUT`이 14:16:20과 14:17:34에 둘(409 뒤 다시 한 번),
  둘 다 `STARTUP TCP probe succeeded`
- `GET`으로 두드리면 `405`. 코드가 `req.method !== "POST"`에 405를 주는 그대로다
- 결론: 409는 겹친 조작 때문에 한 번 튄 것이고 새 판이 돌고 있다

## 반복 3 (2026-11-25 밤) — 끝

예정은 1번이었는데, 사용자가 심사용 스크린샷을 찍어 달라고 해서 그쪽을 먼저 했다.
**결론: 시뮬레이터로는 못 찍는다. 실기기에서 찍어야 한다.** 코드는 결국 안 고쳤고
되돌렸다.

- 코드에 이미 스위치가 있었다: `--dart-define=PK_REAL_PAYWALL=true`
  (`paywall_presenter.dart`의 `usesRealPaywall`). **고칠 것이 없었다**
- 그 스위치로 시뮬레이터에 띄웠더니 Paywall 대신 토스트가 떴다:
  "아직 구독 상품이 없어요. 준비되면 여기서 시작할 수 있어요."
  상품이 `Prepare for Submission`이라 StoreKit이 아무것도 안 돌려주고,
  그래서 offering에 패키지가 없다
- **시도 1 — StoreKit 설정 파일.** `ios/Parrokit.storekit`을 만들어
  `Runner.xcscheme`의 `LaunchAction`에 걸었다. **효과 없었다.** `flutter run`은
  Xcode 디버거가 아니라 `simctl`로 앱을 띄워서 그 설정이 안 붙는다.
  Xcode에서 직접 Run해야 붙는다. 되돌렸다(파일도 지웠다)
- **시도 2 — 시뮬레이터 릴리즈 빌드.** flutter가 거절한다:
  `Releasemode is not supported by iPhone 17 Pro Max`
- **사용자가 알려 준 것: 실기기 릴리즈 빌드에서는 구독 화면이 뜬다.** 맞는 이야기다.
  샌드박스는 `Prepare for Submission` 상품도 돌려준다. 시뮬레이터만 못 받는다
- 그래서 가장 빠른 길: **실기기에서 구독 화면을 열고 스크린샷을 찍는다.** ASC 업로드도
  어차피 사용자가 한다(브라우저 파일 올리기는 내가 못 한다). 값도 진짜 스토어 값이라
  꾸밀 것이 없다
- 곁다리로 안 것: 플러스·맥스와 연 구독 가격이 저장소 어디에도 없었다. ASC 가격
  화면도 값을 글로 안 내줬다. **실기기 사진으로 받았다**(아래)

### 지금 값 (실기기 Paywall, 2026-11-25)

월간 기준. 연간은 '2달 무료'로 적혀 있다(실제 값은 안 봤다).

| 단계 | 월 값 | 서버 백업 | 매달 패롯 | 예문 하루 |
|---|---|---|---|---|
| 라이트 | ₩4,000 | 10GB | 100 | 30개 |
| 플러스 | ₩7,000 | 20GB | 250 | 80개 |
| 프로(추천) | ₩10,000 | 30GB | 400 | 200개 |
| 맥스 | ₩20,000 | 80GB | 700 | 500개 |

5차에 적힌 ₩2,900·₩7,900은 지난 값이다. 화면은 스토어 값을 그대로 쓰므로 ASC에서
바뀐 것이다. `subscription-plan.md`의 표도 옛값이라 참고할 때 주의한다.

## 반복 4 (2026-11-25 밤) — 끝

1번을 훑다가 **지금 돌고 있는 1.0.5가 11-25 규칙에 막혀 있는 것**을 찾았다.
자세한 것은 1번 항목에 적었다.

- 재는 길: ASC에서 나가 있는 판이 1.0.5인 것을 보고 → 저장소에서 그 버전
  커밋(`a220d4cc`, 07-13)을 찾아 → 그 판이 `crackers`·`parrots`를 앱에서 직접 쓰는지
  `git grep`으로 확인했다. 규칙의 `update` 금지 목록과 맞댔다
- 고친 것: `firestore.rules`의 틀린 주석만. **동작은 안 바꿨다**(바꾸면 구멍이 다시
  열린다). 급히 배포할 것 없다
- 판단이 필요한 것은 아래 '안건'에 적었다
- 곁다리로 본 것: `sentence_cloud_store.dart`와 `notification_prefs.dart`는 멀쩡하다.
  merge 쓰기 셋은 아직 안 봤다
- `flutter analyze`는 돌렸다. Dart는 안 고쳤다

## 반복 5 (2026-11-25 밤) — 끝

merge 쓰기 셋을 마저 봤다. **셋 다 멀쩡하다.** 코드는 안 고쳤다. 자세한 것은
1번 항목에 적었다.

- 재는 기준: '네트워크가 잠깐 끊긴 것을 빈 값으로 보고, 그 빈 값을 다시 써 넣는가'
- 셋 다 아니다. 하나는 값이 로컬 DB에서 오고(서버로 올리는 길), 둘은 자기 칸만 쓴다
- 1번의 데이터 유실 훑기는 여기서 닫는다. 남은 것은 로컬 저장소의 깨진 JSON 하나인데
  이미 못 읽는 값이라 급하지 않다

## 반복 6 (2026-11-25 밤) — 끝

사용자가 "올리고 제출한다"고 해서, 제출에 필요한 것이 다 있는지 ASC에서 확인했다.
**없었다.** 새 항목 3번으로 적었다.

- ASC TestFlight 빌드 목록의 가장 새것이 `1.0.5 (97)`, 2026-07-14다. 전부 Expired
- 11월에 올린 `1.0.6+1xx`는 전부 Firebase App Distribution(Ad Hoc)으로 간 것이다
- ASC에 2.0.0 버전 기록도 빌드도 없다. **스크린샷만으로는 제출이 안 된다**
- 번호를 하나씩 밀었다(옛 3~7번이 4~8번이 됐다)

## 반복 6 덧붙임 — App Store 아카이브를 만들었다 (11-26)

사용자가 "만들어라"고 해서 돌렸다. **아카이브는 됐고 IPA 내보내기에서 막힌다.**
까닭과 푸는 법은 3번 항목에 적었다. 요점은 같은 이름의 배포 인증서가 둘인데
Store 프로파일이 옛것(US, 2027-03-13 만료)을 물고 있고 키체인에는 새것(KR,
2027-11-01 만료)뿐이라는 것이다. Xcode에 Apple ID가 없어 프로파일을 새로 만들지
못한다.

- 코드는 안 고쳤다. 서명 설정도 안 건드렸다
- 디스크에 844.6MB짜리 아카이브가 생겼다. 올린 뒤에는 지워도 된다

## 반복 7 (2026-11-26) — 끝

8번을 보러 갔다가 **틀린 걱정이라는 것을 알았다.** 코드는 안 고쳤다.

- `debugPrint` 26곳을 하나씩 읽었다. 오류는 거의 없고 대부분 흔적이다
- 오류 길은 이미 `AppLogger.e`(118곳)로 Crashlytics에 간다. 챗봇도 catch는 이미
  `.e`이고, 저장소 쪽 `debugPrint`는 `rethrow` 앞이라 같은 오류가 위에서 올라간다
- 바꿔 끼웠으면 Crashlytics에 흔적만 쌓였을 것이다. **안 하는 것이 맞다**
- 남은 물음(`.w`를 `.e`로 올릴지)은 판단이라 안건으로 넘겼다

**6차에서 틀린 기록을 바로잡은 것이 이걸로 다섯 번째다**(배포 어긋남, 구독 상품,
Crashlytics 35곳, 규칙의 '옛 앱 없다', 그리고 이 항목). 기록을 믿지 말고 재는 것이
6차에서 가장 값이 컸다.

## 반복 8 (2026-11-26) — 끝

Organizer 업로드가 막혀서 배포 로그를 읽었다. **서명이 아니라 rsync였다.**
PATH를 씻고 IPA를 뽑아 냈다. 자세한 것은 3번 항목에 적었다.

- 코드는 안 고쳤다. 저장소에 남긴 것도 없다(ExportOptions.plist는 스크래치패드에 뒀다)
- `build/ios/ipa/parrokit.ipa` 122MB, 2.0.0+130, 새 Store 프로파일로 서명됨
- 올리는 것은 자격 증명이 필요해서 사용자가 한다

## 반복 8 덧붙임 — 2.0.0 (130)을 올렸다 (11-26 00:18)

Transporter 대신 Xcode Organizer로 올라갔다(`Uploaded with warnings`). 경고는
iOS 27 SDK 예고 하나뿐이고 2027년 4월부터라 지금 심사와 무관하다.

- 00:20 기준 ASC TestFlight 목록에는 아직 안 떴다. 처리 대기 중이다
- 3번 'ASC에 올라간 빌드가 7월 것뿐이다'는 **이것으로 풀렸다.** 뜨는 것을 보고
  확인하면 닫는다

## 반복 8 덧붙임 2 — App Store 스크린샷을 만들었다 (11-26)

사용자가 자러 가면서 "만들고 폴더만 기록해 놔 달라"고 했다.

**폴더: `store-assets/screenshots/`** (저장소 안, git에 올린다)

- `raw/` — 기기 화면 그대로 **9장**
- `captioned/` — 같은 화면에 문구를 얹은 것 **9장**
- `README.md` — 무엇이 들었고 무엇을 왜 뺐는지, 다시 만드는 법

**반복 23에서 3장 → 9장으로 늘리고 디자인을 다시 잡았다**(사용자가 "이거밖에 안 되냐,
디자인이 구리다"고 해서). 자세한 것은 아래 '반복 23'을 본다.

크기는 **1320 × 2868**로 애플 6.9인치 요구 크기와 같다. 그대로 올라간다.

들어 있는 것: 홈, 학습하기, 따라 말하기.

**뺀 것과 까닭**: 시뮬레이터 계정에 보여 줄 내용이 없다.
- 보관함(클립)·쇼츠 — 클립 썸네일이 전부 검은 네모다. 시험용 클립이 실제로 검은
  영상이다. "이 기기에만 있어요" 경고 띠도 같이 뜬다
- 보관함(문장) — 맨 위가 시험 문장이다("This is a very long practice sentence…")
- 커뮤니티 — 글이 둘뿐이고 제목이 "안녕하세요 / 헤헤"다
- 구독 Paywall — 시뮬레이터에서는 안 뜬다(위 3번 항목 참고)

더 넣으려면 **실기기에서 진짜 클립과 글을 몇 개 만든 뒤** 찍는 것이 빠르다.

**내가 못 하는 것: ASC에 파일 올리기.** `Choose File`이 macOS 파일 선택 창을 띄우는데
브라우저 도구에 파일을 집어넣는 기능이 없다. 구독 상품 8개의 심사용 스크린샷도
마찬가지다. 사용자가 올린다.

## 반복 9 (2026-11-26) — 끝

값을 재서 셋을 갱신했다. **코드는 안 고쳤다.** 고치려던 한 조각이 판단거리로 밝혀져
안건으로 옮겼다.

- **3번 닫았다.** `2.0.0 (130)`이 `Ready to Submit`이다(ASC TestFlight). 00:20 업로드
- **7번 R2 토큰: 아직 안 바뀌었다.** 시크릿이 `@v1` 그대로다. `ELEVENLABS_API_KEY`만
  `@v2`다
- **7번 App Check: 아직 켤 때가 아니다.** 2.0.0이 심사도 안 들어갔다. 지금 켜면 돌고
  있는 1.0.5가 전부 막힌다
- **5번 '서버가 놓치면 잠긴다'를 고치려다 멈췄다.** `resolveSubscription`을 다섯 줄
  고치면 되는 줄 알았는데, 그 동작이 5차의 **결정**이고 시험 이름에도 박혀 있다
  ('서버가 무료라고 해도 그대로 따른다'). 뒤집으면 값을 치르는 쪽이 바뀔 뿐이라
  사용자가 정할 일이다. 선택지 셋을 안건에 적었다
- 곁다리로 본 것: `Post.status`는 **아무도 안 쓴다.** 글은 `delete()`로 바로 지우고,
  `status: 'deleted'`를 적는 곳은 댓글 한 군데뿐이다(`community_repository_comment.dart:82`).
  글 목록도 `status`로 거르지 않는다. 지금은 쓰지 않는 뼈대라 **고장은 아니다.**
  다만 4번 'UGC 필터'를 서버에 넣을 때 **상태로 숨기는 길이 없다**는 뜻이라 같이 봐야 한다

## 반복 10 (2026-11-26) — 끝

2번의 약관·방침을 **원문으로 읽었다**(Notion). 적혀 있던 것이 다 맞았고, 대신 **공짜로
푸는 길 하나**와 **반려 위험을 낮추는 사실 하나**를 찾았다. 코드는 안 고쳤다.

- 앱이 가리키는 주소는 `info_section.dart`의 Notion 페이지 둘이다(개인정보 처리방침,
  이용 약관). `WebDocumentScreen`으로 앱 안에서 연다
- **시행일**: 두 문서 모두 공고일 11-24, 시행일 12-01. 오늘이 11-26이다.
  **2.0.0을 수동 배포로 두고 12-01 이후에 내보내면 그냥 풀린다.** 심사는 지금 넣어도 된다
- **사업자 정보**: 적혀 있던 대로 없다. 약관 '문의'와 방침 제11조 모두 'Parrokit 운영자'
  + Gmail 한 줄뿐이다
- **자동 갱신**: 약관 제6조 3항에 **있다.** Paywall 아래 약관 링크로 닿는다. 4번의
  '자동 갱신 문구' 반려 위험이 생각보다 낮다
- 곁다리로 맞춰 본 것(다 맞는다)
  - 방침 제4조 위탁 목록에 **Cloudflare R2가 들어 있다.** 11-18 이전 목록이 아니다
  - 방침 제10조 4항 "유료 재화·구독 상태는 서버에서만 변경되도록 제한"은 **지금 사실이다**
    (11-25 `firestore.rules` 배포). 그 전에는 글만 그랬다
  - 약관 제7조 3항 '패롯 충전분이 환불되면 회수한다'는 `revokeRefundedParrots`와 맞는다
  - 약관 제8조 5항 '탈퇴하면 패롯·크래커가 소멸한다'는 `deleteAccount`와 맞는다

## 반복 11 (2026-11-26) — 끝

`round6-loop.md`가 돈 항목에서 콕 집어 놓은 둘을 아직 안 봤길래 쟀다.
**둘 다 멀쩡하다. 코드는 안 고쳤다.** 자세한 것은 5번 항목에 적었다.

- 장부 멱등 키: `applyLedger` 열셋 전부 붙어 있다. 커뮤니티 질문 셋은 `writeWallet`을
  쓰는데 거기도 키와 `ledgerExists` 검사가 둘 다 있다
- 환불 회수: 잔액보다 많아도 음수로 안 간다. 자르고 로그를 남긴다
- 질문 등록은 `postId`를 앱이 정해 보내고 서버가 중복을 막아서, 다시 눌러도 두 번 안 깎인다

6차에서 '적혀 있던 걱정이 사실이 아니었다'가 이걸로 여섯 번째다. 다만 이번 것은
틀린 기록이 아니라 **아직 안 본 것**이었다.

## 반복 12 (2026-11-26) — 끝

보안 쪽에서 아직 안 본 자리를 봤다. **클립 파일이 영구 공개 주소로 나간다.**
방침에 적은 것과 다르다. 코드는 안 고쳤다(판단거리라 안건으로 옮겼다).

- 재는 길: `R2_PUBLIC_BASE_URL`을 쓰는 자리를 따라가 `r2PublicUrl`→`r2FinishUpload`→
  앱의 `r2_storage_service.dart:111`까지 맞춰 봤다. 그 주소가 클립의 `downloadUrl`로
  저장되고 재생도 그걸 쓴다
- `pub-<해시>.r2.dev`는 공개 접근을 켠 버킷에만 주는 주소다
- 방침 제10조 5항("서명된 일회용 주소를 통해서만 접근 허용")과 어긋난다
- **다만 뚫린 것은 아니다.** 키에 Firestore 자동 id(무작위 20자)가 들어가고,
  클립 문서는 규칙상 주인만 읽는다. 주소를 맞힐 길이 없다
- 같이 확인한 것: 클립 하위 컬렉션 규칙이 전부 `request.auth.uid == userId`다.
  남의 클립 목록을 읽을 수 없다

## 반복 13 (2026-11-26) — 끝

`users` 문서를 아무 로그인 계정이나 읽는다는 것을 찾았다. **6차 보안 항목 중 가장 크다.**
코드는 안 고쳤다 — 지금 조이면 돌고 있는 1.0.5의 커뮤니티가 깨진다.

- 재는 길: 규칙의 `allow read: if request.auth != null`을 보고 → `user.dart`의
  `toJson`으로 문서에 무엇이 들어가는지 세고 → 왜 열어 뒀는지
  `community_repository.dart`의 닉네임 조회까지 따라갔다
- 노출되는 것: `email`, `fcmTokens`, `blockedUserIds`, 재화 잔액, 구독 상태
- 정작 커뮤니티가 쓰는 것은 `displayName` 하나다
- 선택지 셋을 안건에 적었다. 3번(민감한 칸을 하위 컬렉션으로 빼기)이 옛 앱을
  안 깨면서 급한 것부터 막는 길이다

## 반복 14 (2026-11-26) — 끝

새로 찾기보다 **어제 적은 것을 바로잡고, 아침에 바로 움직일 수 있게 정리했다.**

- **내가 적은 것을 정정했다.** 반복 13에서 "민감한 칸을 빼는 3번 길은 옛 앱이 안
  깨진다"고 적었는데 **틀렸다.** 1.0.5가 `fcmTokens`를 `users/{uid}`에 직접 쓴다.
  서버가 새 자리만 읽으면 그 사람들에게 알림이 안 간다. **서버가 두 자리를 다 읽어야
  한다.** 항목에 적어 뒀다
- **ASC를 봤더니 2.0.0 버전 기록이 아직 없다.** 빌드는 `Ready to Submit`인데 버전을
  안 만들었다. 이 글 맨 앞에 순서를 적어 뒀다
- 맨 앞에 '아침에 할 일'과 '정해 주셔야 하는 것 여섯'을 넣었다. 이 파일이 길어져서
  깨어나자마자 읽을 자리가 필요했다

## 반복 15 (2026-11-26) — 끝

값만 다시 재려다 **배포 어긋남을 하나 찾았다.** 올린 빌드 130에 커밋 안 한 작업이
들어 있다. 맨 앞에 적었다.

- 다시 잰 것(다 그대로다)
  - ASC 배포 화면: `1.0.5 Ready for Distribution`. **2.0.0 버전 기록 아직 없음**
  - R2 시크릿: `@v1` 그대로. 안 바뀌었다
  - `onSubscriptionEvent`: 해시 `033bfa5b`, `ACTIVE`. 11-25에 올린 그대로다
- 새로 본 것: 작업 트리에 내 것이 아닌 변경이 있다(앵무새 GIF 교체). 파일 시각과
  `unzip -l`로 **빌드 130에 들어간 것을 확인**했다
- `flutter analyze` 깨끗. 그 작업에 손대지 않았다

## 반복 16 (2026-11-26 04:07) — 끝

값만 쟀다. **아무것도 안 바뀌었다.** 적을 새 사실이 없어 커밋하지 않았다.
(ASC `1.0.5 Ready for Distribution`, 저장소 `81a7dd76`, 작업 트리 그대로, IPA 00:10)

## 반복 17 (2026-11-26 04:4x) — 끝

**저장 한도를 비켜 가는 길을 찾았다.** 돈이 새는 길이다. 5번 항목에 적었다.
코드는 안 고쳤다 — 고치는 길 둘 다 업로드를 실제로 해 봐야 하는데 지금 못 한다.

- 재는 길: `r2SignUpload`의 한도 검사 → `storageStatus`가 보는 값이
  **기록된 숫자**인 것 → 그 숫자를 올리는 것이 `r2FinishUpload`뿐인 것 →
  `r2PresignPut`에 `ContentLength`가 없는 것, 넷을 이어 봤다
- 자막 입력 경로는 **실제 목록을 세서** 같은 구멍이 없다. 클립 경로만 그렇다
- 선택지 둘을 안건에 적었다

## 반복 18 (2026-11-26 05:07) — 끝

값만 쟀다. **아무것도 안 바뀌었다.** 커밋하지 않았다.

## 반복 19 (2026-11-26 05:4x) — 끝

빌드 130에 들어간 앵무새 작업이 **시험을 통과하는지** 봤다. 통과한다.

- `flutter test` → `All tests passed!`, **2,034개**. 커밋 안 된 작업이 들어간 트리 그대로
- `flutter analyze`도 깨끗하다(반복 15에서 확인)
- 그래서 '그대로 130으로 낼지' 정할 때 **깨진 데가 없다는 것은 받쳐 준다.**
  화면이 제대로 보이는지는 시험이 못 본다 — 그건 기기에서 봐야 한다
- 저장소와 ASC는 그대로다

## 반복 20~22 (2026-11-26 06:07~07:07) — 끝

값만 쟀다. 셋 다 **아무것도 안 바뀌었다.** 커밋하지 않았다.

## 반복 23 (2026-11-26 07:4x) — 끝

사용자가 깨어 "스크린샷이 이거밖에 안 되냐, 디자인이 구리다"고 해서 다시 만들었다.
둘 다 맞는 말이었다 — 3장은 내가 몸을 사린 것이다.

- **9장으로 늘렸다**: 홈, 학습하기, 따라 말하기, 문장 추가, 문장함, 단어장,
  커뮤니티(문장 탭), 더보기(지갑), 클립함
  - 문장함은 **시험 문장이 안 보이는 자리까지 내려서** 찍었다
  - 커뮤니티는 글이 둘뿐인 게시판 대신 **문장 탭**을 썼다. 거기가 훨씬 낫다
- **디자인을 다시 잡았다**: 바탕을 브랜드 파랑 `#0064FF`과 연파랑 `#F3F8FD`로 번갈아
  두고, 제목을 96pt로 키우고 설명 한 줄을 더하고, 기기 화면에 흰 테두리와 그림자를 둘렀다
- 앱에 손댄 것: `문장 추가` 시트에 문장 한 줄을 넣고 **저장하지 않고 닫았다.**
  데이터는 안 늘었다. 소리 끄개를 잘못 눌렀다가 되돌렸다
- 남은 흠 셋은 `README.md`에 적었다: 단어장의 `aaaa`, 클립함의 검은 썸네일,
  홈 말풍선 잘림. 사용자가 정하면 다시 찍는다
- **내 기록이 틀려 있어 같이 고쳤다.** 맨 앞 '아침에 할 일'과 아래 설명이 아직
  '3장'이라고 적고 있었다

## 반복 24~25 (2026-11-26 아침) — 끝

사용자가 깨어 스크린샷을 손봤다. 그 일과 기록 맞추기를 했다. **코드는 안 고쳤다.**

- 스크린샷을 **10장**으로 늘렸다(애플 최대). 사용자가 직접 찍어 준 둘을 넣었다
  (`문장 추가`, 정리한 `클립함`). 시뮬레이터 입력이 한글·영어를 다 깨뜨려서
  그 화면은 내가 못 찍는다
- **ASC가 셋을 `File dimensions are invalid`로 거절했다.** 파일 탓이 아니다 —
  열 장이 1320×2868, RGB, ICC 없음으로 속성이 같다(`sips`·PIL로 확인). 7장은
  들어가고 3장만 막혔다
  - 가장 그럴듯한 까닭: **6.9인치 슬롯이 최대 10장인데 1.0.5에서 물려받은 것이
    이미 들어 있다.** 3 + 7 = 10이면 나머지 3이 거절된다
  - 대비책으로 `alt-1290/`에 1290×2796짜리 열 장을 만들어 뒀다
  - **내가 단정할 뻔한 것**: 내 브라우저 창에서 1.0.5 페이지를 보고 "1.0.5에
    올리고 있다"고 적을 뻔했다. 사용자는 다른 브라우저로 일하고 있었다.
    내 창은 내 창일 뿐이다
- 기록 맞추기: '아침에 할 일'이 아직 '버전 기록이 없다', '9장'이라고 적고 있었다

## 반복 26 (2026-11-26 08:1x) — 끝

사용자가 "ASC 일은 퇴근하고 할 테니, 앱 안에서 정말 출시해도 되는지 보고 코드리뷰도
하고 있어라"고 해서 **기기에서 눌러 보기 시작했다.** 코드는 안 고쳤다.

### 눌러 본 것 (다 멀쩡하다)

- 쇼츠 → `연습` → 클립 상세로 넘어간다
- 클립 상세: 자막 세 줄, `한 줄씩 멈춤`·`반복`·`자막`·`0.75배`, 구간 목록 다 나온다
- 더보기 데이터 칸: `백업`·`불러오기`·`받아 둔 영상`·`임시 파일` 네 개 다 뜬다
- `문장·단어 주고받기` 시트: `파일로 내보내기`·`파일에서 불러오기` 정상
- 앱 정보가 **2.0.0 (130)** — 올린 빌드와 같다

### 확인하고 넘어간 것

- **`개발` 칸의 `네이티브 플레이어 시험`은 출시 빌드에 안 나온다.** 디버그 빌드라
  보인 것이고, 화면(`more_screen.dart:108`)과 라우터(`app_router.dart:88`) **양쪽**이
  `if (!kReleaseMode)`로 막는다. 심사에 안 걸린다

### 눈에 띈 것

- **임시 파일이 143MB다.** 시험 계정인데도 그렇다. `임시 파일` 칸이 그 값을 보여 주고
  지우는 길도 있으니 막다른 길은 아니지만, 실제 사용자 기기에서 얼마나 커지는지는
  모른다. 하루 한 번 도는 `cleanupCaptionInputs`는 **서버(R2)** 쪽이라 기기 임시
  파일과는 다른 것이다. 급하지 않아 적어만 둔다

### 안 건드린 것

- **회원탈퇴.** 버튼이 `더보기` 맨 아래 빨갛게 있는데, 잘못 누르면 사용자 계정이
  지워진다. 들어가 보지 않았다

## 반복 27 (2026-11-26) — 끝

**빌드 130에 들어간 커밋 안 된 앵무새 작업을 코드리뷰했다. 아무도 안 본 코드라
거기부터 봤다. 문제없다 — 그대로 내도 된다.**

### 앵무새 작업 코드리뷰 (`parrot_frames.dart`, `nest_preview.dart`, `stage_preview_screen.dart`)

CLAUDE.md의 최소 규칙("비동기 뒤 mounted 검사와 자원 해제")을 기준으로 봤다.

- **`mounted` 검사: 있다.** 두 화면 다 `await` 뒤에 `if (!mounted) { loaded.dispose(); return; }`
  꼴이다. **안 쓰게 된 그림을 거기서 버리는 것까지** 한다. 흔히 빠뜨리는 자리인데 돼 있다
- **자원 해제: 있다.** `ParrotFrames.dispose()`가 프레임을 하나씩 버리고,
  `nest_preview.dart:79`와 `stage_preview_screen.dart:885`가 각각 그걸 부른다.
  `load()` 안에서는 `finally`로 `codec.dispose()`도 한다
- **실패 처리: 있다.** 못 읽으면 `null`을 돌려주고 앵무새 없이 둥지만 그린다
- **메모리: 괜찮다.** GIF가 `1024 × 1024`에 **프레임 4개**다. 다 풀어도 **약 16MB**
  (프레임당 4MB). 재 보고 적는다 — 프레임이 수십 개였으면 문제였을 자리다
- `frameAt`도 `totalMs <= 0`과 프레임 하나짜리를 먼저 거른다
- 옛 코드(스프라이트 시트 PNG를 직접 자르던 것)보다 **짧고 안전해졌다**

받치는 값: `flutter analyze` 깨끗, `flutter test` **2,034개 통과**(반복 19).

### 그래서

'앵무새 작업을 130으로 낼지'는 **내도 된다** 쪽이다. 남는 것은 화면이 의도대로
보이는지인데, 스크린샷에 새 앵무새가 멀쩡히 나왔고 기기에서도 홈이 정상이다.

## 반복 28 (2026-11-26) — 끝

`wallet.ts`의 `applyLedger` 둘레를 봤다. **서버는 단단한데 앱이 한 자리에서 그 막음을
못 쓰게 만든다.** 5번 항목에 적었다. 코드는 안 고쳤다(2.0.0에 못 들어가고, 실제로
환전을 눌러 확인할 수 없다).

- `applyLedger` 자체는 멀쩡하다. 트랜잭션 안에서 `ledgerExists`로 막고, 다섯 칸
  (`parrots`·`subParrots`·`crackers`·`exampleCredits`·`assistCredits`) 모두 **쓰기 전에**
  음수를 거른다. 구독 패롯을 먼저 깎는 `subFirst`도 환전에서는 꺼 둔다
- 구멍은 **환전의 `requestId`**다. 앱이 부를 때마다 `Uuid().v4()`로 새로 만들어서
  재시도 보호가 통째로 죽는다. 다른 길(`example_credits`, `assist_usage_section`)은
  제대로 바깥에서 만들어 넘긴다. 환전 하나만 다르다
- 재는 길: 서버의 키 모양 → 앱의 호출부 → 다른 호출부와 맞대기, 셋을 이었다

## 반복 29 (2026-11-26) — 끝

`adReward.ts`를 봤다. **돈이 들어오는 길인데 깨끗하다. 고칠 것 없다.**

뚫릴 자리를 하나씩 짚어 봤는데 다 막혀 있다.

- **지급량을 서버가 정한다.** `{parrots: AD_REWARD_PARROTS}`다. 콜백에 실려 온
  `reward_amount`를 쓰지 않는다. 서명을 위조할 수 없는 데다, **설령 구글 쪽에서
  양이 바뀌어 와도 우리 값이 바뀌지 않는다**
- **되풀이 못 한다.** 장부 키가 `ad_{transactionId}`다. 같은 콜백을 다시 쏴도
  두 번 안 들어간다. 그래서 시각 검사가 따로 없어도 된다
- **받는 사람 검사.** `userId`가 비었거나 `/`가 들어 있으면 거른다.
  **없는 사용자에게 문서를 새로 만들지 않는다**(`user.exists` 확인)
- `transactionId`는 `[A-Za-z0-9_-]{1,128}`만 받는다
- `customData`가 `credit-v1`이 아니면 지급하지 않는다. 시험용 `verify-only`가
  섞여 들어와도 안전하다
- **공개키를 12시간 캐시한다.** 매번 받지도 않고, 키가 바뀌어도 따라간다
- 서명 대상이 `&signature=` 앞까지 — AdMob SSV 규격 그대로다
- **실패했을 때 되돌려주는 값이 맞다.** 키를 못 받으면 `500`(다시 보내 달라),
  서명이 틀리면 `400`, 지급이 터지면 `500`이다
  - 이것이 반복 2에서 `onSubscriptionEvent`에 **내가 넣어야 했던 바로 그 꼴**이다.
    광고 쪽은 처음부터 돼 있었다
- 로그도 조심스럽다. 서명이 틀린 요청을 적을 때 **파라미터 이름만 남기고 값은 빼고**,
  `user_id`는 가린다

## 반복 30 (2026-11-26) — 끝

`r2.ts`를 봤다. **남의 파일을 건드릴 길이 없다. 고칠 것 없다.**

- 콜러블 넷(`r2SignUpload`·`r2FinishUpload`·`r2SignDownload`·`r2DeleteObject`)이
  **모두** `requireUid` → `readKey`/`isOwnedKey`를 지난다
- `isOwnedKey`는 `users/{uid}/...`와 `caption-inputs/{uid}/...`만 받는다.
  `..`·`//`·앞 슬래시·제어문자도 거른다
- **지우기는 두 갈래 다 막혀 있다.** 옛 Firebase Storage 주소로 들어와도
  (`legacyFirebaseKeyFromUrl`) 지우기 전에 `isOwnedKey`를 본다

### 의심했다가 아니었던 것

옛 키가 `clips/...` 꼴이면 `isOwnedKey`가 거절해서 **1.0.5 사용자가 옛 파일을 영영
못 지우는** 모양이 된다고 보고 재 봤다. **아니었다.**

- 1.0.5가 Firebase Storage에 올릴 때 쓴 경로는
  `users/${uid}/clips/{remoteDocId}/video.mp4`다
  (`clip_migration_repository_impl.dart:117,128` of `a220d4cc`). `isOwnedKey`를 지난다
- 앞에 `users/`가 없는 `clips/{remoteDocId}/...`는 **Google Drive 쪽 경로**였다
  (같은 파일 399줄, 바로 위가 "Google Drive 연결을 확인하고 있어요"). Storage 키가 아니다

### 곁다리로 받친 것

`cleanupCaptionInputs`의 주석이 **"공개 버킷에 사용자 음성이 남아 있으면 안 되니"**라고
적고 있다. 7번의 '클립 파일이 영구 공개 주소로 나간다'가 맞다는 뜻이다 —
버킷이 공개인 것을 코드 주석도 알고 있다.

## 반복 31 (2026-11-26) — 끝

`questions.ts`의 **채택과 만료 환불이 겹칠 때**를 봤다. **두 번 안 나간다. 고칠 것 없다.**

걱정한 모양: 채택 보상(`accept_{postId}`)과 만료 환불(`question_expired_{postId}`)은
**장부 키가 서로 다르다.** 그래서 멱등 키만으로는 둘 다 나가는 것을 못 막는다.
답변자에게 보상이 가고 질문자에게 환불도 가면 크래커가 두 배로 샌다.

재 보니 **상태로 막는다.**

- 채택은 `questionStatus`가 `resolved`나 `expired`면 거절한다
  (`questions.ts:118,124`)
- 만료 환불은 `questionNeedsRefund`가 `questionStatus !== "waiting"`이면
  건너뛴다(`questionExpiry.ts:16`, 주석도 "채택됐거나 이미 환불한 질문은 건너뛴다")
- 둘 다 **같은 글 문서를 트랜잭션 안에서 읽고 쓴다.** 동시에 돌면 한쪽이 다시 돌면서
  상대가 바꿔 둔 상태를 보고 걸린다. 파이어스토어 트랜잭션이 그걸 보장한다
- `ledgerExists` 검사는 그 위에 한 겹 더 있다

맡겨 둔 크래커 셈도 맞는다. 걸 때 `-reward`, 채택이면 답변자에게 `+reward`,
만료면 질문자에게 `+reward`. 세 군데 모두 `post.rewardCrackers` 한 값에서 온다.

### 코드리뷰 지금까지

| 본 것 | 결과 |
|---|---|
| 앵무새 작업(빌드 130) | 깨끗 — 그대로 내도 된다 |
| `wallet.ts` `applyLedger` | 서버는 단단, **환전 `requestId`만 구멍** |
| `adReward.ts` | 깨끗 |
| `r2.ts` | 깨끗 |
| `questions.ts` | 깨끗 |

**코드 결함은 환전 하나뿐이다.** 서버 쪽은 생각보다 잘 잠겨 있다.

## 반복 32 (2026-11-26 11:0x) — 끝 (중단)

커뮤니티 질문·투표 탭을 눌러 보려다 **사용자가 쓰고 있는 시뮬레이터를 건드렸다.**
바로 멈췄다.

- 화면에 떠 있던 것은 커뮤니티가 아니라 **파일 선택 창**(`On My iPhone`)이었다.
  `Parrokit_백업_*.zip`과 `Parrokit_문장단어_*.json`이 보였다 — 사용자가 불러오기를
  열어 둔 상태였다
- 내 탭 둘이 그 위에 떨어졌다. 고르거나 지운 것은 없다

### 규칙으로 적어 둔다

**사용자가 깨어 있을 때는 시뮬레이터를 먼저 건드리지 않는다.** 기기는 하나고 둘이
같이 쓸 수 없다. 눌러 볼 일이 있으면 **먼저 물어본다.**

- 자는 동안에는 괜찮았다. 깨어 있으면 다르다
- 코드리뷰·로그 읽기·값 재기는 언제든 해도 된다. 기기를 안 쓴다

## 반복 33 (2026-11-26) — 끝

기기를 안 쓰는 일만 했다. **돌고 있는 1.0.5가 지금 서버·규칙과 맞는지** 봤고,
1번에 **환전**을 보탰다. 코드는 안 고쳤다.

실마리는 `wallet.ts`의 주석이었다 — "전에는 앱이 빼는 양과 넣는 양을 둘 다 정해서
보냈다". 그래서 1.0.5가 환전을 어떻게 하는지 봤더니 **콜러블을 부르지도 않는다.**
`runTransaction`으로 자기 문서의 `parrots`·`crackers`를 직접 쓴다. 규칙이 막는 칸이다.

### 1.0.5에서 막혀 있는 자리 (지금까지 센 것 전부)

`git grep`으로 1.0.5(`a220d4cc`)가 재화 칸을 직접 쓰는 곳을 다 셌다.

| 어디 | 무엇이 깨지나 |
|---|---|
| `firebase_user_service.dart:88-90` | **환전** (크래커↔패롯) |
| `community_repository_question.dart:32` | **질문 올리기**(크래커 차감) |
| 같은 파일 `:83` | **채택 보상**(크래커 지급) |
| `coins_to_parrots_migration.dart:24,26` | 옛 `coins`가 `parrots`로 안 옮겨짐 |
| `firebase_user_service.dart:48-50` | 사용자 문서 갱신 일부 |

- `:27-28`의 `initUserDocument`는 **새 계정이면 `create`라 통과한다.** 이미 있는
  문서에 다시 쓰면 `update`가 되어 막힌다
- **연습 보상은 목록에 없다.** 1.0.5가 크래커를 그 길로 쓰지 않는다

### 크기

환전이 들어오면서 **무료 사용자의 흐름이 끊긴다**(연습 → 크래커 → 환전 → 패롯 →
AI 기능). 다만 **쓰는 사람이 아주 적다**(App Store에 평점·리뷰가 아직 없다).

판단은 그대로다: 규칙을 푸는 쪽이 '앱이 자기 패롯을 올린다'는 구멍을 다시 여는 것이라
더 나쁘다. **2.0.0이 나가면 저절로 풀린다.** 사용자가 11-25에 '그냥 둔다'로 정했다.
다만 **막힌 자리가 생각보다 넓다는 것**은 적어 둔다.

## 반복 34 (2026-11-26) — 끝

1.0.5에서 **깨진 범위의 끝을 그었다.** 서버 쪽 기능은 멀쩡하다. 코드는 안 고쳤다.

### 부르는 함수는 다 살아 있다

1.0.5가 부르는 콜러블 아홉(`createNaverCustomToken`, `generateChatbotResponse`,
`generateTts`, `generateVideo`, `getChatbotUsage`, `getVideoOperationStatus`,
`listElevenLabsVoices`, `listTtsVoices`, `listVideoGenerations`)이 **전부 그대로
배포돼 있다.** 없어진 것이 하나도 없다.

### 자동 자막도 안 깨진다 — 서버가 두 곳을 다 본다

여기가 제일 걱정이었다. 앱의 간판 기능인데, 11-18에 저장소를 R2로 옮겼으니
**Firebase Storage에 올리는 1.0.5가 끊겼을 수 있다**고 봤다. 아니었다.

- 1.0.5는 `_storage.ref('caption-inputs/{uid}/{requestId}/source.ext')`로
  **Firebase Storage**에 올리고 그 경로를 `generateCaptions`에 넘긴다
- 서버는 **둘 다 본다**: `captioningAi.ts:95`가 `getStorage().bucket().file(...)`,
  `:96`이 `r2Head(...)`다. 옛 앱이 올린 자리도 찾아 읽는다
- `mirrorLegacyUpload`는 `users/`로 시작하는 키만 옮기므로 `caption-inputs/`는
  안 옮겨진다. **그래도 위의 두 곳 읽기가 메운다**

### 그래서 1.0.5의 상태

| 되는 것 | 안 되는 것 |
|---|---|
| 자동 자막, 챗봇, TTS, 영상, 음성 목록 | 환전 |
| 가입(새 계정 `create`) | 질문 올리기 |
| 글·댓글 읽기와 쓰기(재화가 안 걸린 것) | 채택 보상 |
| 광고 보상(서버 콜백이라 규칙과 무관) | 옛 `coins` 이전 |

**끊긴 것은 앱이 Firestore에 재화를 직접 쓰던 길뿐이다.** 서버를 거치는 길은 다 산다.
간판 기능이 사는 것이 다행이다.

## 반복 35 (2026-11-26) — 끝

**돌고 있는 서버 로그를 훑었다.** 기기는 안 썼다. 코드도 안 고쳤다.

- 최근 200줄에서 오류를 걸러 보니 **나온 것이 하나뿐**이다:
  `suggestSentenceInfo`의 App Check 경고. 그 밖에는 조용하다
- 그 경고는 **막고 있지 않다.** 바로 다음 줄이
  `Allowing request with invalid AppCheck token because enforcement is disabled`다.
  요청은 지나간다
- 시뮬레이터 디버그 빌드라서 나온 것이다(App Attest 없음)
- **얻은 것**: App Check을 언제 켜도 되는지 **로그로 재는 법**. 7번 항목에 적었다.
  `verifications`의 `app`이 실기기에서도 `INVALID`면 켜면 안 된다

서버가 조용하다는 것 자체가 값이다. 11-25 배포 뒤로 터지는 함수가 없다.

## 반복 36 (2026-11-26 13:1x) — 끝

ASC의 2.0.0 쪽을 읽었다(`/distribution/ios/version/inflight`). 기기는 안 썼다.
**둘은 끝났고, 하나가 잘못 돼 있다.**

### 끝난 것

- **스크린샷 `10 of 10 App Screenshots`.** 1206×2622로 다시 만든 열 장이 다 들어갔다
- **빌드 `2.0.0 (130)`이 붙어 있다**

### ⚠️ 잘못 돼 있는 것

**배포 방식이 `Automatically release this version`으로 켜져 있다.**
라디오 상태를 직접 읽었다:

```
Manually release this version                     checked: false
Automatically release this version                checked: true   ←
Automatically release this version after ...      checked: false
```

약관 시행일이 **12-01**인데 오늘이 **11-26**이다. 심사가 1~3일이면 **11-27~29에 자동
배포**되고, **시행 전 약관을 달고 나간다.** 2번 항목이 말하는 바로 그 일이다.

`Manually release this version`으로 바꾸고 `Save`만 누르면 된다. 심사는 지금 넣어도
되고, 통과해도 누르기 전에는 안 나간다. **내가 바꾸지 않았다 — 사용자 계정 설정이다.**

### 남은 것

1. 배포 방식을 수동으로 (위)
2. 구독 상품 8개에 `paywall.png` 올리고 각각 `Add for Review`
3. 제출

## 반복 37 (2026-11-26 13:4x) — 끝

제출을 막을 만한 **ASC 빈칸**이 더 있는지 봤다. **없다.** 기기는 안 썼다.

- **App Review Information 다 차 있다.** 사용자명·비밀번호·이름·성·전화·이메일 여섯 칸
  모두 채워져 있다. **값은 읽지 않았다** — 비었는지만 셌다(비밀번호가 들어 있는 칸이라
  내용을 읽거나 적지 않는다)
  - 로그인이 필요한 앱이라 **이 칸이 비면 애플이 바로 반려한다.** 그 위험은 없다
- `What's New in This Version`·`Description`·`Keywords`도 글이 들어 있다
  (남은 글자 수가 각각 3,906 / 3,125 / 27로 꽉 찬 값이 아니다)
- 수출 규정 서류도 필요 없다(`ITSAppUsesNonExemptEncryption = false`가 IPA에 박혀 있다,
  반복 ~14에서 확인)

### 그래서 제출을 막는 것은 둘뿐이다

1. ⚠️ **배포 방식이 자동**(반복 36). 라디오 하나
2. **구독 상품 8개에 심사용 사진 + `Add for Review`**

나머지는 다 찼다.

### 한 가지 미리 짚어 둘 것

심사자가 그 계정으로 들어가 **구독을 눌러 볼 것이다.** 샌드박스라 Paywall이 뜨고
구매까지 돌아간다. 다만 **그 계정에 클립이 하나도 없으면** 앱이 빈 채로 보여
"기능을 확인할 수 없다"로 걸릴 수 있다. 심사용 계정에 클립 한둘과 문장 몇 개가
들어 있는지 한 번 보시면 좋다. 내가 그 계정으로 들어가 보지는 않았다

## 반복 38~39 (2026-11-26 14:0x~14:4x) — 끝

38은 값만 쟀다(안 바뀜). 머리를 지금 상태로 줄였다.

39에서 **안 보던 심사 항목인 App Privacy를 봤고, 둘이 나왔다.** 2-2번과 2-3번으로
적었다. 코드는 안 고쳤다 — ASC와 방침 쪽 일이다.

- **스토어가 가리키는 방침이 옛것이다.** `parrokit-support.vercel.app/privacy`가
  2026.03.21판이고 살아 있다(`curl` HTTP 200). 거기 "영상 파일은 회사 서버에
  저장되지 않습니다"가 적혀 있는데 **11-18 R2 이전 뒤로 거짓이다**
- 앱 안 링크는 새 Notion 방침이다. **둘이 다르다**
- **App Privacy 신고가 8개월 전 것**이다. 구독을 파는데 `Purchases`가 없다

재는 길: ASC App Privacy 화면 → 거기 적힌 Privacy Policy URL을 `curl`로 열어
본문을 새 방침과 맞댄 것이다.

## 반복 40 (2026-11-26 15:1x) — 끝

39의 줄기를 한 번 더 당겼다. **이용약관도 같은 문제이고 이쪽이 더 크다.** 2-4번에
적었다. 코드는 안 고쳤다.

- Vercel 이용약관도 **2026.03.21판이 "현재 시행 중"**이다
- 본문에 **구독·자동 갱신·인앱결제·패롯·크래커가 한 글자도 없다**(낱말로 세어 봤다)
- **내가 반복 10에서 적은 것을 바로잡았다.** "자동 갱신 고지가 약관에 있다"고 했는데
  그건 Notion 새 약관이고 **아직 시행 전**이다
- 그래서 **1번(수동 배포 + 12-01 이후)**이 그냥 좋은 게 아니라 **필수에 가깝다.**
  12-01 이후면 약관·방침·자동 갱신 고지 셋이 한꺼번에 맞는다
- 못 본 것: 페이월이 어느 약관을 가리키는지. RevenueCat 대시보드에 있다

## 반복 41 (2026-11-26 15:4x) — 끝

**법 관련 자리를 다 훑었다.** 지도를 2-5번에 표로 그렸다. 코드는 안 고쳤다.

- ASC의 **License Agreement는 `Apple's Standard License Agreement`**다. 옛 약관을 문
  커스텀 EULA가 없다. **다행이다** — 있었으면 고칠 자리가 하나 더였다
- Vercel의 `버전 선택`에 **선택지가 `2026.03.21` 하나뿐**이다. 12-01판은 Notion에만
  있다. **거기서 날짜만 바꿔 켜는 식으로는 안 된다**
- 그래서 **고칠 자리는 둘**이다: ASC Privacy Policy URL, 페이월 링크(확인 뒤).
  Vercel 글을 새 내용으로 갈아 끼우면 둘 다 한 번에 풀린다

이 줄기는 여기서 닫는다. 더 당길 데가 없다.

## 반복 42~43 (2026-11-26 16:07, 16:37) — 끝

값만 쟀다. 둘 다 안 바뀌었다. 커밋하지 않았다.

## 반복 44 (2026-11-26 17:0x) — 끝

**환전 `requestId`를 고쳤다.** 6차에서 찾은 코드 결함 중 유일하게 남아 있던 것이고,
설계 판단이 아니라 **빠뜨린 것**이라 손을 댔다(다른 길은 이미 제대로 하고 있었다).

- `exchange_screen.dart`에 `_requestIdFor(금액, 방향)`을 뒀다. 같은 환전을 다시
  누르면 **같은 id가 가고**, 성공하면 비운다. 금액이나 방향이 바뀌면 새로 만든다
- `user_provider` → `user_repository` → `firebase_user_service`로 `requestId`를
  꿰었다. 서비스 안에서 부를 때마다 만들던 `Uuid().v4()`를 지웠다
- 안 쓰게 된 `uuid` import도 지웠다
- **`flutter analyze` 깨끗, `flutter test` 2,034개 통과**
- **2.0.0(130)에는 안 들어간다.** 이미 올라갔으니 다음 판 몫이다
- 사용자의 커밋 안 된 앵무새 작업은 **건드리지 않았다.** 내 파일 넷만 커밋했다

확인 못 한 것: 실제 환전을 눌러 보지 않았다. 누르면 진짜 크래커가 바뀌고,
'시간 초과 뒤 다시 누르기'는 더더욱 만들 수 없다. **코드와 시험으로만 받쳤다.**

## 반복 45 (2026-11-26 17:4x) — 끝

**반복 44에서 고친 환전 규칙에 시험을 붙였다.** 돈 길이라 되돌아가면 안 되는데,
로직이 화면(`StatefulWidget`의 State) 안에 있어서 **시험이 안 걸리는 자리**였다.

- `ExchangeRequestId`로 뺐다(`lib/features/settings/more/domain/exchange_request_id.dart`).
  화면은 `_requestId.of(amount:, parrotsToCrackers:)`와 `.clear()`만 쓴다
- 시험 다섯(`test/features/settings/exchange_request_id_test.dart`)
  - 같은 환전을 다시 누르면 **같은 id**
  - 금액이 다르면 새 id
  - 방향이 다르면 새 id
  - 한 번 끝나면(`clear`) 새 id
  - **서버가 받는 모양인지**: `requestIdOf`의 `[A-Za-z0-9_-]{8,64}`에 맞는지 정규식으로
- `flutter analyze` 깨끗, `flutter test` **2,039개 통과**(다섯 늘었다)
- 사용자의 커밋 안 된 앵무새 작업은 **안 건드렸다**

마지막 시험이 쓸모 있다. 서버 `requestIdOf`는 모양이 틀리면 **조용히 새 id를 만들어**
재시도 보호를 꺼 버린다. 앱이 보내는 id가 그 모양에서 벗어나면 고쳐 놓은 것이
도로 풀리는데, 이제 시험이 잡는다.

## 반복 46 (2026-11-26 18:1x) — 끝

환전과 **같은 꼴이 더 있는지** 다른 길을 다 훑었다. **없다. 고칠 것 없다.**

> **정정(반복 55)**: 하나 있었다. **질문 등록**이다. 이 표는 서버 `requestIdOf`를 쓰는
> 네 길(환전·몫·보상·자막)만 봤는데, 질문 등록은 `requestId`가 아니라 **`postId`를 장부
> 키로 쓴다**. 그래서 이 훑기에서 빠졌다. 반복 55에서 고쳤다.
>
> **정정(반복 56)**: 셋 있었다. 이 표는 **모양만** 봤다 — 서버가 받는 꼴인지는 맞았지만
> **다시 누를 때 같은 값이 가는지는 보지 않았다.** 아래 '자동 자막 ✅'과 TTS가 그래서
> 뚫려 있었다. 반복 56에서 둘 다 고치고, 장부 키 열여섯 자리를 하나씩 다 짚었다.

다만 헷갈리기 쉬운 자리라 **왜 다른지**를 적어 둔다 — 안 그러면 나중에 똑같이
"고치다" 망가뜨린다.

### 앱이 만드는 요청 id는 다 모양이 맞다

서버 `requestIdOf`가 받는 꼴은 `[A-Za-z0-9_-]{8,64}`이고, **틀리면 거절이 아니라
조용히 새 id를 만들어** 재시도 보호를 꺼 버린다. 그래서 전부 확인했다.

| 어디 | 만드는 꼴 | 맞나 |
|---|---|---|
| 환전 | `ex{마이크로초}{난수}` | ✅ (시험으로 박아 뒀다) |
| 예문·도우미 몫 | `ec{밀리초}{난수}` | ✅ |
| 연습·레벨 보상 | `rw{밀리초}{난수}` | ✅ |
| 자동 자막 | `uuid v4` | ✅ (하이픈은 허용 범위 안) |

### 연습 보상은 환전과 다르다 — 고치면 안 된다

`reward_service.dart`도 `requestId ?? newRewardRequestId()` 꼴이라 환전과 같아
보인다. **하지만 여기서는 그게 맞다.**

- **연습 한 번 한 번이 서로 다른 보상 사건이다.** 부를 때마다 새 id가 나야
  각각 받는다. 같은 id를 돌려쓰면 **두 번째 연습부터 보상이 안 나간다**
- 환전이 문제였던 까닭은 **사용자가 같은 환전을 다시 누를 수 있어서**다.
  시간 초과로 실패해 보이면 다시 누른다
- 연습 보상에는 **다시 누르는 길이 없다.** 실패하면 `catch`가
  `RewardGrant(crackers: 0)`을 돌려주고 조용히 넘어간다(`reward_service.dart:67`).
  "보상이 연습을 막아서는 안 된다"가 그 주석이다
- 레벨 보따리는 아예 상관없다. 서버 장부 키가 `levelRewardKey(from, claimed)`로
  **레벨에서 나온다.** requestId를 안 쓴다

남는 흠: 연습 보상이 서버에서는 들어갔는데 호출이 끊기면 **화면에 '짜잔'이 안 뜬다.**
크래커는 받았고 잔액도 `watchUserById`로 곧 따라온다. 못 본 것뿐이라 급하지 않다.

## 반복 47 (2026-11-27 13:4x) — 끝

사용자가 어제 저녁 루프를 껐다가(외출) 오늘 13:45에 다시 켰다. 그 사이에는 사용자가
직접 시킨 리팩터링을 했고, 끝내고 `dev`에 합쳤다(위 '바뀐 것' 반복 47).

### 1. 로컬 저장소에서 '읽기 실패 → 빈 값 → 그대로 저장' 길을 마저 봤다. **없다**

1번 항목의 '아직 더 볼 것'에 남아 있던 마지막 조각이다. `catch`에서 빈 목록·빈 지도로
떨어지는 자리를 다 찾아(`lib/core/content/*store*.dart`) 그 빈 값이 **다시 저장되는지**
따라갔다.

- `my_word_store.dart:285` — 서버 읽기가 실패하면 `remote = const []`로 두고 기기 것만
  보여 준다. **쓰지는 않는다.** `_saveDevice`로 가는 값은 전부 `_loadDevice`가 읽은
  기기 목록이고(362·382·411·438·484·523·559·595·663줄), 서버 쪽 쓰기는 문서 하나씩이다
  (`setMeaning`·`setExamples`·`remove(id)`). 합친 목록을 되쓰는 곳이 없다
- `my_word_store.dart:267`, `sentence_activity_store.dart:271`,
  `word_review_store.dart:127`, `my_sentence_store.dart:44` — `jsonDecode`가 던질 때만
  빈 값이 된다. **그때는 이미 못 읽는 값이다.** `SharedPreferences`를 못 여는 것은
  예외로 올라가지 빈 값이 되지 않는다
- 그래서 `initUserDocument` 같은 모양('잠깐 끊긴 것을 빈 값으로 보고 되쓴다')은
  로컬 쪽에도 없다. 1번 항목의 '더 볼 것'은 이걸로 끝났다

### 2. 남은 것은 사용자가 할 일뿐이다

'지금 남은 것'의 네 걸음(배포 방식 수동, 방침 주소와 App Privacy, 구독 상품 8개 사진,
제출)은 모두 ASC 화면에서 해야 한다. 코드로 혼자 할 수 있는 조각은 다 했다.

### 반복 48에서 할 것

- 기기를 안 쓰는 일만 한다. 눌러 볼 일이 생기면 **먼저 묻는다**
- 사용자가 제출하면 심사를 지켜본다. 그 전에는 '정하실 것'과 '안건'에 적힌 것 가운데
  코드로 미리 재 둘 수 있는 것을 고른다

## 반복 48 (2026-11-27 14:1x) — 끝

1번 항목('이미 나간 앱에서 사용자를 다치게 하는 것')의 '더 볼 것'에 적혀 있던 세 모양
가운데 마지막 것을 봤다: **순서가 뒤집히면 반쪽이 남는 여러 단계 작업.**
(`catch (_)`로 삼키는 쓰기는 반복 4·5, merge 덮어쓰기는 반복 5, 로컬 빈 값은 반복 47.)

### 1. (고쳤다) Drive로 옮기다 엎어지면 보이지 않는 폴더가 남는다

같은 결함을 서버(R2) 쪽에서는 5차 510에 고쳤는데 **Drive 쪽은 안 고쳐져 있었다.**

- `moveClipToServer`는 올린 키를 모아 두고, 뒤 단계가 엎어지면
  `_discardUploadedObjects`로 지운다. `on Exception`이 아니라 `catch (e, st)`로 받는
  까닭까지 적혀 있다(5차 563)
- `moveClipToGoogleDrive`는 **try가 아예 없었다.** 영상·썸네일을 Drive에 올린 뒤
  `upsertJsonFile`(metadata)·`upsertClipSourceRef`·`db.update(db.clips)` 가운데
  하나가 엎어지면 아무도 가리키지 않는 폴더가 Drive에 남는다
- **R2 쪽보다 나쁘다.** 그 폴더에는 `metadata.json`이 들어 있어서
  **다음 클라우드 pull이 그것을 딴 클립으로 주워 온다.** 중복 클립이 생긴다.
  `clip_source_ref_datasource.dart:335`가 바로 그 까닭으로 파일을 하나씩 지우지 않고
  폴더를 통째로 지운다고 적어 두었다
- 다시 눌러 볼 때마다 `remoteDocId`가 새로 나므로(이전 source ref가 안 적혔으니)
  폴더가 하나씩 쌓인다
- **데이터가 사라지는 결함은 아니다.** 기기의 클립은 그대로 남는다(`filePath`를 비우는
  것이 바로 그 실패한 `db.update`다). 사용자의 Drive 용량과 중복 클립이 문제다
- 고친 것: 올린 뒤 `uploadedFolderId = result.folderId`를 적어 두고, 두 `catch` 갈래에서
  `_discardUploadedDriveFolder`로 **폴더를 통째로** 지운다. 지우다 또 실패하면
  `AppLogger.w`만 남기고 원래 오류를 덮지 않는다
- 시험: `test/core/domain/collection_clip/drive_upload_rollback_test.dart` 5개.
  서버 쪽 `server_upload_rollback_test.dart`와 같은 꼴(소스 글자를 본다 — Drift DB와
  Drive 계정이 다 있어야 통째로 부를 수 있어서다). **되돌리기 호출 하나를 지워 보면
  실패하는 것을 확인했다**
- **기기에서 내 보지는 않았다.** Drive 업로드를 일부러 엎어 볼 길이 없다

### 2. 나머지 여러 단계 작업은 순서가 맞다 (고칠 것 없다)

- `moveClipToLocal` — **내려받기 → 원격 지우기 → DB 쓰기** 순이다. 원격을 먼저 지우지
  않는다. DB 쓰기가 엎어지면 클립 행은 아직 원격을 가리키지만 내려받은 파일이 캐시에
  남아 있고, 다시 누르면 같은 길을 다시 간다
- `deleteClipById` — **원격 지우기 → 로컬 DB 트랜잭션 → 파일 지우기** 순이다.
  원격 지우기가 엎어지면 바깥 `try`가 받아 `false`를 돌려주고 **아무것도 안 지운다**.
  R2는 지워졌는데 Firestore 문서가 남는 틈은 있지만(둘이 따로 불린다), 다시 지우면
  낫는다 — S3 DeleteObject는 없는 키에도 성공을 돌려준다. 파일 지우기 실패는 이미
  `AppLogger`로 남긴다
- 서버 `r2DeleteObject` — `r2Delete` 뒤에 `recordObjectSize(uid, key, 0)`다. 뒤가
  엎어지면 **용량이 과다 계상된 채 남는다**(사용자가 한도를 잃는다). 다시 지우면 낫고,
  근본은 안건의 '예약 대사'다. 순서를 뒤집으면 반대로 운영자가 돈을 낸다.
  **지금 순서가 낫다**
- 코드로 따라간 것이다. **기기에서 일부러 엎어 보지는 않았다**

### 반복 49에서 할 것

- 1번 항목은 비었다. 2번은 사용자가 ASC에서 할 일뿐이다
- 사용자가 제출하면 심사를 지켜본다. 그 전에는 4·5·7번 항목에 남은 것 가운데
  **배포가 필요 없는 앱 코드**만 고른다

## 반복 49 (2026-11-27 14:4x) — 끝

4·5·7번에 남은 것은 다 사용자가 정할 일이거나 배포가 필요한 서버 코드였다
(UGC 필터는 서버 트리거, 저장 한도는 서버, App Check·R2 토큰은 사용자, Paywall 글귀는
11-25에 '그냥 올린다'로 정했다). 그래서 아직 아무도 안 본 앱 코드 길을 골랐다:
**로그아웃과 계정 바꾸기.**

### 1. (고쳤다) 기기 캐시가 다른 계정 것이어도 그대로 썼다

**6차에서 새로 찾은 것이다.** 돈 숫자와 차단 목록이 남의 것으로 보이는 길이다.

- `mergeAppUser`(`app_user_merge.dart`)는 인증 → 서버 → 기기 차례로 고른다.
  그런데 **기기 캐시가 누구 것인지 보지 않았다**
- 캐시는 계정별로 나뉘어 있지 않다. `UserPrefs`가 `user.id`·`user.parrots` 같은
  **한 벌만** 쓴다. `signOut`이 그 아홉 칸을 지우지만(`UserPrefs.clear`), 지우기 전에
  앱이 죽으면 남는다
- 그 뒤 **다른 계정으로 들어왔는데 서버 문서를 못 읽으면**(시간 초과·오프라인.
  `user_repository.dart`가 여섯 곳에서 `catch`로 삼키고 `server = null`로 둔다)
  `??`가 전 사람 캐시로 떨어졌다
  - **전 사람의 `parrots`·`subParrots`·`crackers`·`blockedUserIds`·안 읽은 알림 수가
    이 사람 화면에 떴다**
  - 더 나쁜 것: `getCurrentUser`가 바로 `_userPrefs.saveUser(user)`를 부른다.
    **그 값이 이 사람 것으로 적힌다.** 서버가 다시 읽히면 덮이지만, 그 전에 환전·구매를
    누르면 앱이 가진 잔액으로 화면을 그린다
  - 이름·메일·사진은 인증 정보가 먼저라 가려졌다. **숫자와 차단 목록은 서버와 기기뿐이라
    그대로 새어 나왔다**
- 차단 목록이 남의 것이면 커뮤니티가 **엉뚱한 사람을 가린다**
- 고친 것: `local.id`가 `uid`와 다르면 **없는 것으로 본다**. 한 줄이다
- 서버가 읽히는 보통 길에서는 **아무것도 달라지지 않는다**(서버가 먼저다).
  내 캐시도 그대로 쓴다
- 부르는 자리 일곱 곳 모두 `UserPrefs.loadUser()`가 준 캐시를 넘긴다.
  일부러 남의 캐시를 넘기는 자리는 없다
- 시험 3개를 `app_user_merge_test.dart`에 보탰다(전 5 → 8).
  **가드를 지워 보면 `parrots`가 9999로 새는 것을 확인했다**
- `flutter analyze` 깨끗, `flutter test` **2,045개 통과**
- **기기에서 내 보지는 않았다.** 로그아웃 중간에 앱을 죽이고 다른 계정으로 오프라인
  로그인하는 상황을 만들어야 한다

### 2. 함께 본 것 (고칠 것 없다)

- `UserPrefs.clear()`는 **자기 아홉 칸만 지운다.** `SharedPreferences.clear()`가
  아니다. 로그아웃이 문장·단어·연습 기록·XP를 지우지 않는다
- `UserRepository.signOut()`은 네 공급자를 각각 `try`로 감싸고 **무엇이 실패했는지
  로그에 남긴 뒤** 캐시를 비운다. 하나가 막혀도 나가는 길이 막히지 않는다
- 남는 흠: `UserPrefs.clear()`는 `_prefs`가 `null`이면 **조용히 아무것도 안 한다.**
  그래서 1번 가드가 그 뒤를 받친다

### 반복 50에서 할 것

- 사용자가 제출하면 심사를 지켜본다
- 남은 앱 코드 길 가운데 아직 안 본 것: **백업 불러오기가 기기 데이터를 덮는 규칙**
  (`progress_transfer.dart`). 반쯤 적용되면 무엇이 남는지

## 반복 50 (2026-11-27 15:0x) — 끝

백업 되돌리기가 기기에 쌓인 것을 덮는지, 반쯤 적용되면 무엇이 남는지 봤다.
**고칠 것은 없었다.** 5차가 이 길을 이미 여러 번 다졌다(362·387·388·566). 무서워 보였던
가정 하나는 재 보니 아니었다.

### 1. 진도 되돌리기(`importProgress`)는 멀쩡하다

- **덮어쓰지 않고 합친다.** 백업에 없는 키는 건드리지 않는다. 주석이 까닭까지 적어 두었다
  ("복원은 되돌리는 일이지 지우는 일이 아니고, 지우면 복원 뒤에 생긴 기록까지 날아간다")
- **아무 키나 쓸 수 없다.** `isProgressKey`로 앞머리를 보고, 목록에 든 것만 쓴다.
  고장 난 백업이나 누가 손본 백업이 알림 설정 같은 딴 칸을 덮지 못한다
- **종류를 붙여 적는다.** JSON만으로는 3과 3.0을 못 가려서, 되돌릴 때 `int`가 `double`이
  되면 SharedPreferences가 딴 칸에 넣어 아예 못 읽는다. 그걸 막아 두었다
- 한 칸을 못 적으면 그 칸만 건너뛴다. **반쯤 적용되면 적힌 것은 백업 값, 안 적힌 것은
  기기 값이다.** 섞이지만 사라지지는 않는다
- 백업 글을 못 읽으면 `0`을 돌려주고 나머지 되돌리기를 이어 간다

### 2. 파일 되돌리기(`restoreBackup`)도 멀쩡하다

- zip 안 이름이 묶음 밖을 가리키면(`../`) 풀지 않는다(`safeExtractPath`)
- **DB를 먼저 복사해 두고**(`paro.db.bak_{ts}`) 시작한다. 중간에 엎어지면 그 사본을
  제자리로 돌려놓고 던진다. 성공했을 때만 사본을 지우고 앱을 다시 켠다
- 임시 폴더는 성공·실패 모두 `finally`에서 지운다. 지난 사본도 시작할 때 치운다(5차 388)
- 클립을 안 고르면 파일을 아예 건드리지 않는다

### 3. (재 봤다) 실패한 되돌리기가 기존 클립 영상을 덮지는 않는다

**덮을 수 있다고 의심했는데 아니었다.** 되돌리기 실패 때 되돌아가는 것은 DB뿐이고, 이미
제자리로 옮겨진 파일은 그대로 남는다. 그래서 "옛 DB + 새 파일 = 옛 제목 아래 딴 영상"이
되는지 봤다.

- 되지 않는다. 기기의 클립 파일 이름이 **`{밀리초}_{uuid v4}.mp4`**다
  (`file_staging_service.dart:88·108`). 서로 다른 파일이 같은 이름을 가질 수 없다
- 그래서 남는 것은 **옛 DB가 가리키지 않는 고아 파일**이다. 용량만 먹는다.
  `sweepOld`는 임시 폴더만 쓸어서 아무도 치우지 않는다. 급하지 않다

### 4. (새로 적음) 백업 zip에 다른 계정의 진도가 섞인다

- `exportProgress`는 SharedPreferences의 **모든 키**를 훑어 앞머리만 보고 담는다.
  진도 키에는 계정 id가 붙어 있는데(`parrokit.sentence_activity.v1.{accountId}`)
  **그걸 가리지 않는다**
- 그래서 한 기기에서 두 계정을 썼으면, 한 계정이 만든 백업 zip에 **다른 계정의 연습 기록·
  XP·크래커 장부·문장별 친밀도가 함께 담긴다**
- 되돌릴 때도 그 키를 그대로 적는다. 다른 계정으로 로그인한 상태에서는 **그 값이 화면에
  보이지는 않는다**(각 계정이 자기 키만 읽는다). 기기에 남을 뿐이다
- 크기: 자격 증명이나 메일은 아니다. 혼자 두 계정을 쓰는 경우라면 제 데이터다.
  한 기기를 둘이 나눠 쓰면 남의 연습 기록이 백업에 실린다
- **안 고쳤다. 안건에 적었다** — 계정으로 가리면 계정을 바꿔 쓴 사람은 옛 계정 진도가
  백업에서 빠진다. 어느 쪽이 맞는지는 사용자가 정할 일이다

### 5. 8번 항목의 틀린 단정을 바로잡았다

"`debugPrint`를 `AppLogger`로 바꾸면 Crashlytics에 흔적만 쌓인다"가 틀렸다.
Crashlytics로 가는 것은 `.e`뿐이다. 자세한 것은 8번 항목.

### 반복 51에서 할 것

- 사용자가 제출하면 심사를 지켜본다
- 아직 안 본 앱 코드 길: **문장·단어 클라우드 동기화가 두 기기에서 엉킬 때**
  (`sentence_cloud_store.dart`·`word_cloud_store.dart`의 pull/push 순서).
  반복 4에서 '문서 하나씩 쓴다'까지만 봤고 **순서와 충돌은 안 봤다**

## 반복 51 (2026-11-27 15:3x) — 끝

문장·단어 클라우드 동기화를 봤다. **엉킬 구조가 아니다. 고칠 것 없다.**
pull/push로 두 벌을 맞추는 코드가 아예 없다 — 그래서 '순서와 충돌'이라는 걱정 자체가
어긋난 것이었다.

### 1. 두 저장소의 구조가 다르다 (둘 다 합치기를 하지 않는다)

- **문장**(`MySentenceStore`): 로그인하면 **클라우드가 유일한 저장소**다.
  `load`는 `cloud!.load`를 그대로 돌려주고, `add`도 클라우드에만 쓴다.
  기기 쪽(`parrokit.my_sentences.v1.*`)은 **게스트 전용**이다. 두 벌이 없으니 어긋날 일이 없다
- **단어**(`MyWordStore`): 클라우드가 먼저고 **기기가 보조**다. `load`는 서버 것에
  '서버에 없는 기기 단어'만 덧붙인다(언어+낱말로 맞춰 본다). 겹치면 서버가 이긴다.
  기기 쪽에 쓰는 값은 늘 `_loadDevice`가 읽은 기기 목록이고, 서버 쪽은 문서 하나씩 쓴다
  (`setMeaning`·`setExamples`·`remove(id)`). **합친 목록을 되쓰는 곳이 없다**(반복 47에서도 쟀다)

### 2. 재 본 것 — 셋 다 이미 막혀 있다

- **서버 시각이 아직 없는 문서**: `add`가 `createdAt`을 `serverTimestamp()`로 쓴다.
  방금 쓴 것을 바로 읽으면 그 칸이 비어 있고, `load`가 `addedAt!`으로 정렬한다 →
  터지는가? **아니다.** `_fromDoc`이 `?? DateTime.now()`로 받친다. 주석에 까닭까지 적혀 있다
- **단어 정렬**: `(a.addedAt ?? DateTime(0))`로 비교한다. 비어 있어도 안 터진다
- **클라우드 읽기가 실패하면 문장이 사라져 보이는가**: Firestore는 모바일에서 오프라인
  캐시가 **기본으로 켜져 있다**(앱에 `Settings`를 건드리는 코드가 없다). 캐시로 뜬다.
  **기본값에 기대고 있다는 것만 적어 둔다**

### 3. 새로 적음 — 작은 것 둘 (안 고쳤다)

- **문장 추가가 서버에서 거절되면 예외가 그대로 올라간다.** 단어는 같은 자리에서
  `catch`로 받아 기기에 저장하고 "서버에 저장하지 못해 이 기기에 저장했어요"를 띄운다
  (`WordAddResult.savedOnDevice`, 시험도 있다). 문장에는 그 길이 없다
  - 부르는 자리 넷 가운데 `try`가 있는 곳은 `sentence_collection_preview.dart` 하나다
  - **한 줄로는 못 고친다.** 기기에 저장해도 로그인 사용자의 `load`는 클라우드만 보므로
    그 문장이 **안 보인다.** 보이게 하려면 `load`를 단어처럼 합치기로 바꿔야 한다 — 구조 변경이다
  - 언제 터지나: 규칙이 거절할 때다. 오프라인은 쓰기가 버퍼에 남아 던지지 않는다.
    잃는 것은 **방금 타이핑한 문장**이고 저장된 자료는 아니다. 그래서 급하지 않다
- **두 기기가 같은 순간에 같은 문장을 넣으면 중복이 생길 수 있다.** 중복 검사가
  읽고-쓰기이고 문서 id가 무작위(`'my-${doc().id}'`)라 서로를 못 막는다.
  한 사람이 두 기기에서 같은 문장을 같은 순간에 넣어야 하므로 아주 좁다

### 반복 52에서 할 것

**코드로 혼자 할 수 있는 앱 쪽 일이 말라붙었다.** 반복 50·51이 연달아 '고칠 것 없음'이다.
남은 것은 셋뿐이다.

1. 사용자가 ASC에서 할 네 걸음(위 '지금 남은 것')
2. 사용자가 정할 안건(`users` 읽기, 클립 공개 주소, 웹훅 잠김, 저장 한도, 백업 계정 섞임,
   `AppLogger.w` → `.e`, 유료 전환)
3. 배포가 필요한 서버 코드(UGC 필터, 저장 한도 예약 대사)

그래서 다음 반복은 **제출 상태와 심사 진행을 보는 것**으로 둔다. 제출 전이면 ASC 값을
다시 재서 '지금 남은 것'이 아직 맞는지 확인하고, 틀린 데만 바로잡는다.

## 반복 52 (2026-11-27 16:0x) — 끝

제출 상태를 보려 했다. **ASC는 못 봤다.** 대신 서버 쪽을 실제 값으로 다시 쟀다.
**고칠 것은 없었고, 기록 두 줄을 오늘 값으로 바꿨다.**

### 1. ASC는 재지 못했다

브라우저 세션이 끊겼다(`/login?...&authResult=FAILED`). **로그인하지 않았다** —
사용자의 비밀번호와 2단계 인증이 필요한 일이다. 그래서 '지금 남은 것'의 네 걸음
(배포 방식·방침 주소·App Privacy·구독 상품 사진)과 제출 여부는 **이번에 확인하지 못했다.**
돌아오셔서 ASC를 열어 두시면 그때 잰다.

### 2. 배포 어긋남은 없다 (오늘 다시 쟀다)

- `functions:list`로 **배포된 함수 36개**를 받아 저장소의 `export const`와 하나씩 맞췄다.
  **안 나간 함수도, 소스에 없는 유령 함수도 없다**
  - 처음 비교에서 다섯(`createNaverCustomToken`·`mirrorLegacyUpload`·
    `onCommunityCommentCreated`·`onUserFileDeleted`·`onUserFileUploaded`)이 유령처럼 보였는데,
    **내 grep이 선언 꼴을 놓친 것이었다**(`functions.https.onCall`, `onObjectFinalized`,
    `onObjectDeleted`, 줄바꿈된 `functions\n.firestore`). 소스에 다 있다. 단정 전에 다시 봤다
- 소스를 올린 때가 `11-24 14:03 ~ 11-25 14:16 UTC`다. `functions/`의 마지막 커밋이
  11-25(`159557b9`, 구독 지급 재시도)이고 **그것이 그 배포다**
- 그래서 **'배포 필요: 없다'가 아직 맞다**

### 3. 실시간 로그 9시간에 오류가 없다

`11-26 22:05Z ~ 11-27 07:05Z`(= 11-27 07:05~16:05 KST) 308줄을 봤다.

- 돌아간 함수는 셋뿐이다: `onvoteendnotification`(10분마다 55회),
  `onexpiredquestionrefund`(30분마다 19회), `suggestsentenceinfo`(6줄)
- **터진 것이 없다.** 유일한 경고는 이미 아는 App Check 경고다
  (`Decoding App Check token failed` → 강제가 꺼져 있어 요청은 지나간다, 반복 35)
- **돈이 오가는 함수는 한 번도 안 불렸다**: 구독 이벤트·광고 보상·환전·연습 보상·
  레벨 보따리·몫 사기·자막·챗봇 모두 0건. 그래서 5번 항목의 돈 결함들을
  **아직 아무도 겪지 않았다**. 위 '알아 두실 것'에 적었다
- 커뮤니티는 활동이 없다: `vote candidates=0`, `due posts=0`가 매번이다.
  **왜인지는 로그로 가릴 수 없다** — 1.0.5가 규칙에 막혀서인지, 쓰는 사람이 없어서인지.
  막힌 쓰기는 앱에서 거절되므로 함수까지 오지 않는다

### 4. (재 봤다) 예약 함수가 매번 콜드 스타트인데, 돈이 새는 것은 아니다

로그에 `Starting new instance. Reason: AUTOSCALING`이 19번 중 18번 찍혀서 재 봤다.

- 호출 수가 하루 약 192회(144 + 48)다. 무료 한도는 **월 200만 회**다
- 쿼리는 매번 0건을 맞춘다. 0건 매치도 읽기 1회로 세므로 하루 수백 건이다.
  무료 한도는 **하루 5만 읽기**다
- 그래서 비용은 사실상 0이다. **고칠 것 없다**

### 반복 53에서 할 것

- ASC가 열려 있으면 네 걸음과 제출 여부를 잰다. 안 열려 있으면 **로그인하지 않고** 넘어간다
- 서버 로그를 다시 훑는다. 특히 **돈이 오가는 함수가 처음 불리는 때**를 잡으면,
  그때가 5번 항목의 결함들이 실제로 걸리는지 보는 첫 기회다

## 반복 53 (2026-11-27 16:3x) — 끝

ASC는 여전히 못 본다(세션이 끊겨 있고 로그인하지 않는다). 그래서 **공개된 약관·방침을
글자까지 다시 읽었다.** 이건 로그인 없이 잴 수 있고, 심사와 법 양쪽에 걸리는 자리다.
**기록 세 군데를 바로잡고 두 가지를 새로 찾았다.**

### 1. 방침·약관 모두 아직 옛 판 하나뿐이다

두 페이지의 '버전 선택'에 **`2026.03.21`이 유일한 선택지**다. 12-01 새 글은 공개 사이트에
안 올라가 있다. **ASC가 가리키는 글이 아직 옛것이다**(2-2번 그대로).

### 2. 바로잡음 — '영상을 저장하지 않는다'가 세 군데다

감사는 한 문장(제2조 ℹ️)만 짚었는데 **세 군데**다: 제2조 ℹ️, 제8조(안전성 확보 조치),
제10조 1·2항. 자세한 것은 2-2번에 적었다.

가려서 말하면: **자막용 임시 원본에는 맞는 말**이고(하루 지난 것을 지운다),
**'서버에 보관'을 고른 클립에만 틀린 말**이다. 방침이 그 둘을 가리지 않는다.

### 3. 바로잡음 — '방침 제10조 5항'은 시행 중 방침에 없다

감사와 안건이 "방침 제10조 5항: 저장된 파일은 서명된 일회용 주소를 통해서만 접근 허용"을
근거로 들고 있었다. **시행 중 방침의 제10조는 3항까지다.** 그 문장은 Notion 새 방침 것이다.
약관 제6조 3항을 새 약관 것으로 착각했던 것과 **같은 꼴**이다(반복 40). 7번 항목과 2-2번에
꼬리표를 달았다.

### 4. (새로 찾음) 약관에도 같은 거짓이 있다

감사는 **방침만** 짚었는데, 약관에도 있다.

> 제5조 3항: "회사는 자막 생성 처리를 위해서만 사용자 콘텐츠를 임시적으로 처리하며,
> 처리 완료 후 회사 서버에 **영상 원본을 영구 보관하지 않습니다**."

R2에 보관하는 클립이 있으므로 **이 문장도 지금은 틀렸다.** 고칠 때 방침만 고치면
약관이 남는다.

### 5. (새로 찾음) 약관이 재화를 아직 '코인'이라 부른다

- 제2조와 제4조가 유료 재화를 **'코인'**으로 정의하고 설명한다. 앱은 2026-05-27에
  **패롯**으로 이름을 바꿨다(`22ce8c93`). 스토어에 걸린 약관과 앱 화면의 낱말이 다르다
- 약관이 **아예 모르는 것**: 구독, 패롯·크래커, 환전, 커뮤니티(질문·채택), 광고 보상.
  앱에는 다 있다. 시행 중 약관은 '영상 올리면 자막 만들어 주고 코인을 깎는다'까지다
- 2-4번('구독 이야기가 없다')과 같은 뿌리인데, **재화 이름까지 어긋난다는 것은 새로 적는 것**이다

### 6. 서버는 그대로 조용하다

`11-27 01:35Z ~ 07:35Z` 208줄. 돌아간 함수는 예약 둘과 `suggestSentenceInfo`뿐이고
터진 것이 없다. **돈이 오가는 함수는 여전히 0건**이다.

### 반복 54에서 할 것

- ASC가 열려 있으면 잰다. 아니면 로그인하지 않고 넘어간다
- 사용자에게 말씀드릴 것이 하나 늘었다: **방침을 고칠 때 약관도 같이 고쳐야 한다**
  (제5조 3항, 재화 이름). 2번 항목의 '사용자가 할 일'에 들어간다
- 서버 로그를 다시 훑는다

## 반복 54 (2026-11-27 17:0x) — 끝

5번 항목에 오래 남아 있던 **'돈이 샜는지 알 길이 없다'를 반쯤 풀었다.** 아직 아무도 안 본
앱 코드 길(구매 복원)을 따라가다 찾았다.

### 1. (고쳤다) 돈 낸 사람이 잠긴 것을 운영자가 알 수 있게 했다

- 5번 항목의 큰 결함: 서버가 `expired`를 적은 뒤 재구독 웹훅을 놓치면
  `resolveSubscription`이 **서버를 먼저 보므로**(5차 결정) RevenueCat이 '구독 중'을 들고
  있어도 앱은 무료로 본다. **알 길이 사용자가 말해 주는 것뿐이었다**
- **새로 짚은 것: 구매 복원으로도 안 풀린다.** 복원은 RevenueCat 쪽만 고치고 앱은 서버를
  본다. 더 나쁜 것은 복원 뒤 화면이 **"복원했어요"라고 말한다** —
  `subscription_actions.dart`가 RevenueCat의 entitlement만 보고 말을 고른다.
  돈을 낸 사람은 '복원됐다'는 말을 듣고도 기능이 잠겨 있다
- 고친 것: `subscriptionLockedOut(server:, revenueCat:)`을 `subscription_state.dart`에 두고,
  `SubscriptionProvider._notify`가 상태가 바뀔 때마다 재 본다. 참이 되면 `AppLogger.e`로
  적는다 → **출시 빌드에서 Crashlytics까지 올라간다**
  - 적는 것은 **단계와 상태뿐이다**(`free/expired`, `pro`). 누구인지는 적지 않는다
  - 스냅샷마다 적으면 Crashlytics가 덮이므로 **한 번만** 적는다(`_loggedLockedOut`).
    꼴이 풀리면 다시 적을 수 있게 되돌린다
- **화면 동작은 바꾸지 않았다.** 서버를 먼저 보는 것은 5차의 결정이라 뒤집지 않았다.
  복원 뒤 글귀도 손대지 않았다(6차는 글귀를 다루지 않는다)
- 시험 열: 규칙 5개(`subscription_state_test.dart`)와 자리 지킴 3개
  (`subscription_provider_test.dart`). **규칙에서 `!server.isActive`를 빼 보면 둘이
  실패하는 것을 확인했다**
  - 해지 예약·결제 밀림(`canceled`·`grace`)은 기간 안에는 쓸 수 있으니 **잠긴 것이 아니다**.
    그것도 시험에 넣었다
- `flutter analyze` 깨끗, `flutter test` **2,053개 통과**
- **기기에서 내 보지는 않았다.** 웹훅을 일부러 놓치게 만들 길이 없다

### 2. 함께 본 것 (고칠 것 없다)

- `IapProvider.restorePurchases`는 실패와 '살 것이 없음'을 가려 돌려준다(5차 356).
  `CustomerInfo` 갱신을 리스너로 받고 `dispose`에서 떼낸다
- 광고를 끌지는 `providers.dart`가 **구독 단계와 광고 제거 구매를 함께** 보고 정한다
  (`showsAds(tier:, adsRemoved:)`). 광고 제거만 산 사람도, 구독만 한 사람도 광고가 꺼진다

### 3. 서버는 그대로

ASC는 여전히 세션이 끊겨 못 본다(로그인하지 않는다).

### 반복 55에서 할 것

- ASC가 열려 있으면 잰다
- 이제 Crashlytics에 '돈 낸 사람이 잠겼다'가 올라올 수 있다. **그 기록이 실제로 보이는지는
  사용자가 콘솔을 열어야 안다** — 돌아오시면 함께 본다
- 서버 로그를 다시 훑는다

## 반복 55 (2026-11-27 17:3x) — 끝

**환전과 똑같은 결함을 하나 더 찾아 고쳤다.** 반복 46이 "같은 꼴은 없다"고 적었는데,
그 훑기가 `requestId`를 쓰는 네 길만 봤다. **질문 등록은 `postId`를 장부 키로 써서
빠져 있었다.**

### 1. (고쳤다) 질문 등록을 다시 누르면 크래커가 두 번 깎였다

- 서버 `createQuestion`은 앱이 보낸 글 id로 멱등을 잡는다:
  `const postId = document.id` → `existing.exists`면 `already-exists` →
  장부 키 `question_${postId}`(`functions/src/questions.ts`)
- **그런데 앱이 누를 때마다 새 id를 만들었다.** `AddQuestionUseCase.execute`가
  안에서 `_repository.generatePostId()`를 불렀다(Firestore 무작위 20자)
- 터지는 모양: 등록을 눌렀는데 `shortCallTimeout`(15초)에 걸린다 → **서버에서는 이미 글이
  올라가고 크래커가 깎였다** → 화면은 실패로 보이고 `_isSubmitting`이 풀려 **다시 누를 수
  있다** → 새 id로 가서 **크래커가 또 깎이고 질문이 둘 올라간다**
- 크기: 환전보다 **나쁘다.** 환전은 자기 크래커를 자기 패롯으로 바꾸는 것이었지만,
  이것은 **크래커가 실제로 줄고**(걸린 크래커는 채택이나 만료까지 묶인다) 질문이 둘 올라간다.
  기본값이 100크래커다
- 고친 것: `QuestionPostId`(`features/community/question/domain/question_post_id.dart`)를
  두고 **화면이 들고 있다가** 넘긴다. 제목·본문·걸 크래커가 같으면 같은 id를 다시 쓰고,
  올라가면 비운다. `ExchangeRequestId`와 **같은 꼴**이다(반복 44·45)
  - 꿰맨 길: `question_write_screen.dart` → `community_provider_question.dart` →
    `add_question_usecase.dart`. 유즈케이스는 `postId ?? _repository.generatePostId()`라
    **다른 부르는 쪽(일반 글)은 하나도 안 바뀐다**
- 시험 8개(`test/features/community/question_post_id_test.dart`): 규칙 5개와 자리 지킴 3개.
  Firestore 문서 id로 쓸 수 있는 모양인지, 가짜 글 앞머리(`debug-fake-`)와 겹치지 않는지도 본다
- `flutter analyze` 깨끗, `flutter test` **2,061개 통과**
- **기기에서 내 보지는 않았다.** 15초 시간 초과를 일부러 만들 길이 없다

### 2. 고친 뒤에 남는 것 (적어 두기만 한다)

다시 눌렀을 때 서버가 `already-exists`를 던진다. 그래서 화면은 **"이미 등록된 질문입니다"**
라는 실패 메시지를 보여 주고 화면을 닫지 않는다. **크래커는 두 번 깎이지 않는다**(고친 목적).
다만 사용자는 '올라갔다'는 말을 못 듣는다 — 닫고 목록을 보면 자기 질문이 있다.
`already-exists`를 성공으로 보고 화면을 닫는 것이 더 낫지만, 그건 글귀·흐름이라
6차에서는 하지 않는다. 다음 판 거리로 적어 둔다.

### 3. 답변 채택은 같은 결함이 없다

`acceptAnswer`는 **이미 있는 `postId`와 `commentId`를 보낸다.** 다시 눌러도 같은 값이고,
서버 장부 키가 `accept_{postId}`라 `ledgerExists`가 막는다. 고칠 것 없다.

### 반복 56에서 할 것

- ASC가 열려 있으면 잰다
- **`requestId`도 `postId`도 아닌 다른 멱등 키가 더 있는지** 본다. 반복 46과 55가
  각각 한 쪽만 봤으므로, `applyLedger`·`writeWallet`을 부르는 **열다섯 자리의 키를
  하나씩** 짚어 '그 값을 앱이 다시 눌렀을 때 같게 보내는가'를 따진다

## 반복 56 (2026-11-27 18:0x) — 끝

약속한 대로 **장부 키 자리를 하나도 빼지 않고 다 짚었다.** 열여섯 자리다.
**둘이 더 뚫려 있었다. 둘 다 고쳤다.** 이걸로 이 결함 꼴은 끝났다.

### 1. 장부 키 열여섯 자리 전부

재는 기준은 하나다: **그 키의 변하는 부분을 누가 정하고, 사용자가 다시 눌렀을 때
같은 값이 가는가.**

| 키 | 변하는 부분을 정하는 곳 | 다시 누르면 | 판정 |
|---|---|---|---|
| `ad_{transactionId}` | AdMob SSV 콜백 | 앱이 다시 부르는 길이 아니다 | ✅ |
| `coin_purchase_{eventId}` | RevenueCat 웹훅 | 같다 | ✅ |
| `coin_refund_{eventId}` | RevenueCat 웹훅 | 같다 | ✅ |
| `grantKey(tier, periodEnd)` | 구독 상태에서 나온다 | 같다 | ✅ |
| `expireKey(periodEnd)` | 구독 상태에서 나온다 | 같다 | ✅ |
| `levelRewardKey(from, to)` | 레벨에서 나온다 | 같다 | ✅ |
| `practice_reward_{requestId}` | 앱. **부를 때마다 새것** | 새 보상 사건이 맞다 | ✅ (반복 46) |
| `accept_{postId}` | 이미 있는 글 id | 같다 | ✅ |
| `question_expired_{postId}` | 이미 있는 글 id | 서버 예약 함수다 | ✅ |
| `example_credits_{requestId}` | 앱이 **들고 있다** | 같다 | ✅ |
| `assist_credits_{requestId}` | 앱이 **들고 있다** | 같다 | ✅ |
| `exchange_{requestId}` | 앱이 **들고 있다** | 같다 | ✅ (반복 44에 고침) |
| `question_{postId}` | 앱이 **들고 있다** | 같다 | ✅ (반복 55에 고침) |
| `video_{generationId}`(와 `_refund`) | **서버**가 만든다(`collection().doc().id`) | 새 영상 일이 맞다 | ✅ |
| **`tts_{requestId}`**(와 `_refund`) | 앱. **부를 때마다 새것** | **다르다 → 또 깎인다** | ❌ **고쳤다** |
| **`caption_{requestId}`**(와 `_refund`) | 앱. **부를 때마다 새것** | **다르다 → 또 깎인다** | ❌ **고쳤다** |

반복 46의 표가 이 둘을 "✅ (하이픈은 허용 범위 안)"으로 적어 둔 것은 **모양만 본 것**이다.
모양은 맞았고, **다시 누를 때 같은 값이 가는지는 보지 않았다.** 같은 실수를 세 번째로 했다.

### 2. (고쳤다) TTS를 다시 누르면 패롯이 두 번 깎였다 — 이쪽이 더 급하다

- 서버 `generateTts`는 **만들기 전에** 깎는다(`tts_{requestId}`). 실패하면 돌려준다
- 앱은 `tts_remote_data_source.dart:63`에서 **부를 때마다 `Uuid().v4()`**를 만들었다
- 시간 초과가 **60초**(`generateCallTimeout`)다. 긴 글을 ElevenLabs로 만들면 닿을 수 있다
- 터지는 모양: 60초에 걸린다 → 서버에서는 이미 깎였다(음성까지 만들었을 수도 있다) →
  앱에는 실패로 보이고 **파일이 없으니 캐시도 안 맞는다** → 다시 누르면 **또 깎인다**
- 고친 것: 캐시키(글·언어·목소리·설정의 sha256)로 **요청 id를 들고 있다가** 같은 청이면
  다시 쓰고, 성공하면 지운다. 몫 사기(`assist_usage_section`)와 같은 꼴이다
- **한 파일만 고쳤다.** 데이터소스가 `TtsProvider`에서 한 번 만들어져 오래 살아 있다

### 3. (고쳤다) 자동 자막도 같은 꼴 — 다만 드물다

- 서버 `generateCaptions`도 **만들기 전에** 값 전체를 깎는다(`caption_{requestId}`)
- 앱은 `remote_caption_draft_service.dart:85`에서 부를 때마다 새 `uuid`를 만들었다.
  그 값이 올리는 경로에도 들어간다(`caption-inputs/{uid}/{requestId}/source…`)
- **시간 초과가 9분**이라 TTS보다 훨씬 드물다. 그래도 같은 꼴이라 같이 고쳤다
- 고친 것: 원본 파일 경로와 길이(`{경로}|{밀리초}`)로 id를 들고 있다가 다시 쓰고,
  성공하면 지운다. 덤으로 **다시 누를 때 올리는 경로도 같아져** R2에 고아 원본이 덜 쌓인다

### 4. 확인한 것

- 시험 8개(`test/features/content_studio/ledger_request_id_reuse_test.dart`).
  두 파일에서 '들고 있다 / 다시 쓴다 / 끝나면 지운다 / 더는 uuid를 만들지 않는다'를 본다
- `flutter analyze` 깨끗, `flutter test` **2,069개 통과**
- **기기에서 내 보지는 않았다.** 60초·9분 시간 초과를 일부러 만들 길이 없다
- 두 곳 모두 `uuid` 패키지를 더는 쓰지 않는다. **`pubspec.yaml`은 손대지 않았다**
  (다른 곳에서 쓰고, 사용자의 커밋 안 된 파일이다)

### 반복 57에서 할 것

- **장부 키 쪽은 끝났다.** 열여섯 자리 모두 판정이 붙었다
- ASC가 열려 있으면 잰다. 서버 로그를 다시 훑는다
- 다음 코드 거리: `applyLedger`를 **안 거치는** 돈 길이 남아 있는지
  (예: 앱이 직접 쓰는 debug 광고 보상). 규칙이 막고 있어 출시 빌드에는 없을 것으로 보이지만
  그것도 재서 적는다

## 반복 57 (2026-11-27 18:3x) — 끝

**장부를 안 거치는 돈 길이 있는지 서버와 앱 양쪽을 다 훑었다.**
**출시 빌드에는 없다. 고칠 것 없다.** 반복 56이 '키가 맞는지'를 봤으니, 이번은
'키를 아예 안 쓰는 길이 있는지'다. 이 둘로 돈 길 점검은 닫힌다.

### 1. 서버: 재화를 바꾸는 모든 자리가 장부를 거친다

- 재화 칸(`parrots`·`crackers`·`subParrots`·`exampleCredits`·`assistCredits`)이 바뀌는
  자리를 `functions/src` 전체에서 찾아, 전부 `applyLedger` 또는 트랜잭션 안
  `writeWallet`의 **인자**로 들어가는 것임을 확인했다. 그 바깥에서 재화를 쓰는 곳은 없다
- `FieldValue.increment`를 쓰는 곳은 `communityNotifications.ts` 하나인데
  **`unreadNotificationCount`**다. 재화가 아니다
- `exampleQuota.ts`의 `parrots: 3`은 **값표**다. 쓰기가 아니다

### 2. 앱: 재화를 직접 쓰는 자리가 셋, 출시 빌드에서는 하나도 안 돈다

| 어디 | 무엇 | 지금 |
|---|---|---|
| `firebase_user_service.dart:52` | `initUserDocument`가 `'parrots': 0` | **문서가 없을 때만**(`if (snapshot.exists) return;`). 규칙이 `create`는 허용한다. 맞다 |
| `:85` | `addParrots`가 `transaction.update`로 `parrots` | **debug 광고 보상 길뿐**이다. 규칙이 막는다 |
| `:107` | `addCrackers`가 `transaction.update`로 `crackers` | **부르는 곳이 없다**(죽은 코드) |

- 광고 보상이 서버로 가는지는 `AdService.serverCreditsReward = kReleaseMode`가 정한다.
  **출시 빌드는 늘 참**이라 `admobRewardCallback`(장부 키 `ad_{transactionId}`)으로 간다.
  앱이 직접 쓰는 갈래(`ad_reward_button.dart`의 `else`)는 **debug에서만** 돈다
- `AppUser.toJson`이 재화 칸을 담고 있지만 **Firestore에 쓰는 곳이 없다**(`.toJson()`을
  문서 쓰기에 넘기는 자리가 없음을 확인했다). 1.0.5가 그렇게 썼던 자리다
- 죽은 `addCrackers` 사슬(`UserProvider` → `UserRepository` → `FirebaseUserService`)은
  **지우지 않았다.** 아무도 안 부르니 지금 위험은 없고, 지우는 것은 사용자가 정할 일이라
  `.claude/refactor-notes.md`의 죽은 코드 후보(라)에 그대로 둔다

### 3. 서버 로그

`functions:log`가 한 번 `Failed to list log`로 실패했고 다시 부르니 됐다.
150줄에 예약 둘(`onvoteendnotification` 112, `onexpiredquestionrefund` 38)뿐이고
**돈이 오가는 함수는 여전히 0건**이다. ASC는 세션이 끊겨 못 본다(로그인하지 않는다).

### 반복 58에서 할 것

**돈 길 점검은 닫혔다**(반복 56 키, 반복 57 장부 밖). 남은 코드 거리는 얇다.

- ASC가 열려 있으면 잰다. 서버 로그를 다시 훑는다
- 아직 코드로 안 본 것: **보관 용량을 세는 길**(`storageUsage.ts`의 `recordObjectSize`와
  `users/{uid}.storage`). 돈은 아니지만 구독 혜택의 한도라 같은 결이고,
  저장 한도 구멍(5번)과 이어진다. 안건 쪽 결정은 건드리지 않고 **지금 값이 맞는지만** 본다

## 반복 58 (2026-11-27 19:0x) — 끝

보관 용량을 세는 길을 봤다. **고칠 것 없다.** 세는 쪽은 튼튼하고, 넘칠 때 무엇도
지우지 않는다. 다만 **구독이 잠긴 사람에게 생기는 일**을 하나 새로 적는다.

### 1. 세는 쪽은 두 번 세지 않는다

- `recordObjectSize(uid, name, size)`가 파일마다 `users/{uid}/storage_objects/{id}`에
  크기를 적어 두고 **차이만** 더한다. 같은 값으로 두 번 불려도 `delta = 0`이라 아무 일도
  안 한다. R2 올리기 끝(`r2FinishUpload`)과 옛 Firebase Storage 트리거가 같은 파일에
  겹쳐도 **두 번 세지 않는다**
- 옛 문서 id로 적힌 것은 새 id로 옮기고 지운다(5차 547)
- `usedBytes`와 `objectCount`는 `Math.max(0, …)`이라 **음수로 가지 않는다**
- `onUserFileDeleted`는 **R2에 같은 키가 살아 있으면 0으로 적지 않는다.** R2로 옮기며
  Firebase 사본을 지울 때 용량이 거짓으로 줄지 않게 한 것이다. R2를 묻다 실패하면
  **그대로 둔다**(줄이지 않는다). 둘 다 조심하는 쪽으로 틀려 있다

### 2. 넘쳐도 아무것도 지우지 않는다 (데이터 유실 없음)

- 구독이 끝나거나 단계가 내려가면 `tierFromUserDoc`이 `free`로 보고, `free` 한도는 **0**이다
  (`DEFAULT_STORAGE_QUOTAS`). 그러면 **더 올릴 수 없다**
- **이미 서버에 있는 파일을 지우는 코드는 서버에도 앱에도 없다.** 찾아봤다.
  한도를 넘긴 상태로 그냥 남는다. 데이터가 사라지는 길이 아니다
- 단계 읽기는 앱과 같은 규칙이다: `expired`는 `free`, `grace`·`canceled`는 단계를 지킨다

### 3. 막는 자리는 서버다 (앱이 못 물어봐도 괜찮다)

- 앱의 `StorageQuotaService.check`는 실패하면 `unknown`(`allowed: true`)을 돌려준다.
  "못 물어봤다고 막지는 않는다"는 주석대로다
- **그래도 뚫리지 않는다.** 진짜 문지기는 `r2SignUpload`다:
  `if (size > status.remainingBytes) throw`(`r2.ts:134`). 앱의 물음은 미리 알려 주는
  용도일 뿐이다
- 알려진 구멍은 그대로다: 앱이 `size: 1`로 신고하면 이 검사를 비켜 간다(5번 항목, 안건).
  **이번에 건드리지 않았다**

### 4. (새로 적음) 구독이 잠긴 사람은 서버 저장이 막히고, 구독하라는 말을 듣는다

반복 54의 잠김(웹훅을 놓쳐 서버가 `expired`로 남은 경우)에 **또 하나가 딸려 있다.**

- `tierFromUserDoc`이 `free`로 보므로 한도가 **0**이 된다 → 클립을 서버에 담지 못한다
- 그때 화면이 띄우는 말이 `storageQuotaMessage`의 첫 갈래다:
  **"서버 저장은 구독하면 쓸 수 있어요."** 돈을 낸 사람이 구독하라는 말을 듣는다
- 잠김 자체는 5차 결정이라 뒤집지 않는다. 반복 54에서 **Crashlytics로 올라가게** 해 두었으니
  이 꼴이 생기면 운영자가 알 수 있다. 글귀는 6차에서 다루지 않는다

### 5. 서버 로그

`functions:log`가 또 한 번 실패했다가 다시 부르니 됐다(반복 57과 같다). 80줄에 예약 둘
(`onvoteendnotification` 60, `onexpiredquestionrefund` 20)뿐이다. **돈이 오가는 함수는
여전히 0건.** ASC는 세션이 끊겨 못 본다.

### 반복 59에서 할 것

- ASC가 열려 있으면 잰다. 서버 로그를 다시 훑는다
- 코드로 볼 거리가 거의 없다. 돈·장부·용량·백업·동기화·로그아웃을 다 훑었다.
  다음은 **보안 쪽에서 아직 재지 않은 것** 하나: `firestore.rules`가 막는다고 적어 둔 칸들을
  **규칙 파일만 읽지 말고, 앱이 실제로 그 칸을 쓰려 하는 자리와 맞대어** 본다
  (규칙은 바꾸지 않는다 — 1.0.5가 걸려 있다)

## 반복 59 (2026-11-27 19:3x) — 끝

규칙과 앱의 쓰기를 **자리마다 맞대어 봤다.** 규칙은 한 줄도 바꾸지 않았다(1.0.5가 걸려 있다).
**어긋난 데가 없다. 고칠 것 없다.** 틀렸으면 기능이 조용히 막힐 자리 여섯을 짚어 확인했다.

재는 기준: 규칙이 `changesOnly`·`steppedBy`·키 목록·길이로 좁혀 둔 곳마다, **앱이 실제로
보내는 payload가 그 좁힌 틀 안에 드는가.** 어긋나면 그 기능이 permission-denied로 조용히 막힌다.

| 자리 | 규칙이 좁혀 둔 것 | 앱이 보내는 것 | |
|---|---|---|---|
| 글 조회수 | `viewCount`만, **+1만** | `{viewCount: increment(1)}` 하나 | ✅ |
| 글 추천·스크랩 | 한 칸만, ±1 | 각각 그 칸 하나만 `increment(±1)` | ✅ |
| 댓글 수 | `commentCount`만, ±1 | 배치: 댓글 문서 쓰기 + `{commentCount: increment(1)}` | ✅ |
| 댓글 추천 | `likeCount`만, ±1 | 그 칸 하나만 | ✅ |
| 투표 | `voteOptions`만 + **같은 요청에서 투표자 문서가 새로 생겨야** | 한 트랜잭션에서 `voteOptions` 갱신 + 투표자 문서 `set` | ✅ |
| 신고 | 키 7개 화이트리스트, 사유 네 가지, `createdAt == request.time` | 같은 키, `ReportReason.code`가 `spam·abuse·sexual·other`, `serverTimestamp()` | ✅ |

### 1. 문장 공유 — 틀리기 쉬운 두 자리가 맞게 돼 있다

규칙은 "공개로 바꾸는 쓰기는 **같은 요청에서** 오늘 공유 수를 정확히 1 올리고 10을 넘지
않아야 한다"고 못 박았다(`shareQuotaUsed`). 앱은 한 트랜잭션에서
`share_quota/{날짜}.count = 이전 + 1`과 `visibility: public`을 함께 쓴다. 맞다.

**특히 이 둘이 어긋나면 12월에 공유가 통째로 막혔을 것이다:**

- **시간대**: 규칙은 `request.time + 9h`(KST)로 날짜를 만든다. 앱도
  `now.toUtc().add(Duration(hours: 9))`다 — **기기 시간대가 아니다.** 해외에서 써도 맞는다
- **0 채우기**: 규칙이 `string(t.month())`라 1월은 `"1"`이다. 앱도
  `'${kst.year}-${kst.month}-${kst.day}'`로 **0을 채우지 않는다.** 한쪽만 `01`로 적었으면
  문서 경로가 달라져 `getAfter`가 빈 문서를 보고 **공유가 거절됐다.**
  오늘(11-27)은 둘 다 두 자리라 안 드러나고, **12-01~12-09에 터졌을 것이다**

### 2. 내 단어 — 길이·개수가 규칙과 숫자까지 같다

규칙 `validWord`가 막는 값과 앱이 줄이는 값이 **전부 일치한다**: 낱말 80, 뜻·발음 200,
예문·번역 300, 주제 40, 예문 10개, 유의어 10개. 5차 468에서 "긴 문장이 그대로 들어가
규칙에 걸려 그 단어가 기기에만 남았다"던 그 자리다. **지금은 맞다.**

- 줄이는 방향도 안전하다. 앱은 UTF-16 코드 단위로 세고 규칙은 글자로 세므로,
  앱이 센 수가 늘 같거나 더 크다 → 규칙에 걸리지 않는다

### 3. 규칙이 열어 둔 곳은 안건 그대로

- `users` 읽기가 로그인한 누구에게나 열려 있는 것(반복 13)은 **그대로 두었다.**
  지금 조이면 1.0.5 커뮤니티가 닉네임을 못 읽는다. 안건에 있다
- 하위 컬렉션(`likes`·`scraps`·`clips`·`namespaces`…)은 모두 주인만 읽고 쓴다.
  `storage_objects`는 `read, write: if false`로 **아무도 못 건드린다**(서버만 Admin으로 쓴다)

### 4. 서버 로그·ASC

ASC는 세션이 끊겨 못 본다(로그인하지 않는다). 로그는 반복 58에서 본 뒤로 30분이라
다시 부르지 않았다.

### 반복 60에서 할 것

**코드로 혼자 할 수 있는 점검은 이걸로 거의 다 닫혔다.** 돈·장부·용량·백업·동기화·
로그아웃·규칙까지 훑었다. 남은 것은 사용자가 ASC에서 할 일과 안건, 배포가 필요한 서버 코드다.

- ASC가 열려 있으면 잰다. 서버 로그를 다시 훑는다
- 새로 찾을 거리가 없으면 **지금까지 고친 것들이 서로 어긋나지 않는지** 한 번 훑는다
  (반복 44·48·49·54·55·56에서 고친 자리를 묶어 `flutter test`와 `analyze`로 다시 본다)

## 반복 60 (2026-11-27 20:0x) — 끝

이번 바퀴에 고친 여섯 자리를 **묶어서 다시 봤다.** 기기에서 돌려 보지 못하니, 서로
어긋나지 않는지와 서버가 받아 줄 꼴인지를 코드로 맞대는 것이 할 수 있는 확인이다.
**어긋난 데 없다.** 시험을 조금 넓혔다.

### 1. 고친 여섯 자리

| 반복 | 고친 것 | 배포 |
|---|---|---|
| 44·45 | 환전을 다시 눌러도 두 번 바뀌지 않게(`ExchangeRequestId`) | 앱 |
| 48 | Drive로 옮기다 엎어지면 올린 폴더를 지우게 | 앱 |
| 49 | 기기 캐시가 다른 계정 것이면 쓰지 않게(`mergeAppUser`) | 앱 |
| 54 | 돈 낸 사람이 잠긴 것을 Crashlytics로 올리게 | 앱 |
| 55 | 질문 등록을 다시 눌러도 크래커가 두 번 깎이지 않게(`QuestionPostId`) | 앱 |
| 56 | TTS·자막을 다시 눌러도 패롯이 두 번 깎이지 않게 | 앱 |

**여섯 다 앱 코드다. 배포할 것은 없고, 빌드 130에는 하나도 안 들어간다.**

### 2. 서버가 새 id 꼴을 받아 주는지 (반복 55·56의 위험)

새로 만든 id가 서버 쪽 검사에 걸리면 **기능이 통째로 막힌다.** 그래서 짚었다.

- **자막 경로**: id가 `caption-inputs/{uid}/{id}/source.wav`에 들어간다. 서버는
  `validateCaptionRequest`가 **앞머리·`..`·끝 슬래시만** 보고, `isOwnedKey`가 조각 수와
  `parts[1] == uid`, 제어문자만 본다. `cap{µs}{난수}`는 숫자와 영문뿐이라 **다 통과한다**
- **자막 원본 청소**: `expiredCaptionInputs`가 **`lastModified`로만** 고른다. 이름 꼴을
  보지 않으므로 id가 바뀌어도 하루 뒤 그대로 지워진다(공개 버킷에 음성이 남지 않는다)
- **질문 글 id**: `q{µs}{난수}`가 Firestore 문서 id로 쓰인다. 규칙은 `{postId}`를
  와일드카드로만 받고 꼴을 보지 않는다. 앱에서 글 id 꼴을 따지는 곳은
  `isFakePost`(`debug-fake-` 앞머리) 하나뿐이라 겹치지 않는다

### 3. 장부 키가 서로 겹치지 않는지

- 키 이름 열셋이 모두 다르다. **`question_`과 `question_expired_`만 앞머리가 겹칠 수 있는데,**
  글 id는 `q`로 시작하거나(새 글) Firestore 자동 id(영숫자 20자, 밑줄 없음)여서
  `expired_`로 시작할 수 없다. 섞이지 않는다
- 앱이 붙이는 id 앞머리 다섯(`rw`·`ec`·`ex`·`tts`·`cap`)이 모두 다르다
- 길이는 19~26자다. 서버 `requestIdOf`가 받는 8~64 안이다
  - **시험을 넓혔다**: `request_id_test.dart`가 보던 앞머리 셋에 `tts`·`cap`을 보탰다.
    난수가 가장 작을 때와 가장 클 때 모두 서버 꼴인지 본다

### 4. 고친 것들이 서로 부딪치지 않는지

- 49(캐시 가드)와 54(잠김 기록)는 서로 닿지 않는다. 54는 Firestore 문서를 직접 보고,
  49는 `AppUser`를 만드는 자리다
- 55·56과 44는 모두 '같은 일이면 같은 id'라는 **같은 규칙의 다른 자리**다. 서로 쓰는
  키 이름이 달라 섞이지 않는다
- 48은 Drive 길 하나뿐이라 닿는 데가 없다

### 5. 겸사겸사 짚은 것 (고치지 않았다)

49의 가드는 `mergeAppUser`에 있다. 그런데 **`UserRepository.addCoins`는 캐시를 직접 읽는다**
(`_userPrefs.loadUser()` → `current.id`). 그래서 캐시가 다른 계정 것이면 **남의 문서에 쓰려
한다**. 다만

- 그 길은 **debug 빌드의 광고 보상뿐**이다(`AdService.serverCreditsReward = kReleaseMode`)
- 규칙이 `uid != auth.uid`인 쓰기를 막는다. 출시 빌드에는 이 길이 아예 안 돈다

그래서 위험이 없다. 적어만 둔다.

### 6. 확인

`flutter analyze` 깨끗, `flutter test` **2,069개 통과**. `functions/`는 이번 바퀴에
한 줄도 안 고쳤으므로 `npm run build`는 돌리지 않았다.

### 반복 61에서 할 것

- ASC가 열려 있으면 잰다. 서버 로그를 다시 훑는다
- **코드 점검은 닫혔다.** 새 거리가 없으면 '지금 남은 것'의 네 걸음을 사용자가 보기 좋게
  다시 다듬는 것 말고는 할 일이 없다. 그때는 **아무것도 고치지 않고 그렇게 적는다**

## 반복 61 (2026-11-27 20:3x) — 끝

"코드 점검은 닫혔다"고 적어 두었는데 **한 군데 남아 있었다. 탈퇴다.**
반복 48이 '여러 단계 작업'을 훑을 때 클립 옮기기와 지우기는 봤지만 **탈퇴는 안 봤다.**

### 1. (새로 찾음, 고치지 않았다) 탈퇴해도 서버에 둔 클립이 남는다

자세한 것은 7번 항목에 적었다. 요점만:

- `deleteAccount`는 닉네임·`users/{uid}` 문서와 하위 전부·Auth 계정을 지운다.
  **R2는 손대지 않는다**
- 남는 파일의 주소는 **만료 없는 공개 주소**다. 문서가 지워져 앱은 그 파일이 있다는 것도
  모르는데, 주소를 아는 사람은 계속 받을 수 있다
- 고아를 치우는 예약 함수도 없다(자막 원본 청소는 `caption-inputs/`만 본다)
- 최상위 `sentences`·`words`도 남고, 공개 공유한 문장은 **글쓴이 이름까지 남는다**
- 방침("탈퇴 시 즉시 삭제", 제7조 "지체 없이 파기")과 애플 5.1.1(v)에 걸린다
- **서버 코드라 배포가 필요하고, 사용자 데이터를 지우는 코드다.** 잘못 쓰면 남의 파일이
  날아간다. 그래서 쓰지 않고 **안건으로 넘겼다**(고르는 길 셋을 적어 두었다)

### 2. 지금 당장 누가 겪고 있나

- 로그에 `deleteAccount` 호출이 **0건**이다(최근 60줄). 아직 아무도 탈퇴하지 않았다
- 다만 **1.0.5를 쓰는 사람이 탈퇴하면 더 많이 남는다.** 그 판은 이 콜러블이 없어서
  앱이 직접 문서를 지우고 Auth를 지운다(그마저 `requires-recent-login`으로 막히곤 했다).
  R2 파일은 당연히 남는다
- 그래서 **2.0.0이 나가는 것이 이 항목에도 도움이 된다**(적어도 지우는 순서가 서버로 옮겨진다)

### 3. 서버 로그

60줄에 예약 둘(`onvoteendnotification` 44, `onexpiredquestionrefund` 16)뿐이다.
**돈이 오가는 함수와 탈퇴 모두 0건.** ASC는 세션이 끊겨 못 본다.

### 반복 62에서 할 것

- ASC가 열려 있으면 잰다. 서버 로그를 다시 훑는다
- 탈퇴와 짝이 되는 것 하나가 더 남았다: **차단·신고한 사람이 탈퇴하면** 그 기록
  (`blockedUserIds`, `reports`의 `targetAuthorId`)이 어떻게 되는지. 코드로 잴 수 있다

## 반복 62 (2026-11-27 21:0x) — 끝

차단 쪽을 보다 **알림이 차단을 모른다**는 것을 찾아 고쳤다. 그리고 **내가 오늘 낸 흠
하나를 발견해 고쳤다** — 서버 시험 둘이 내가 지운 앱 파일을 읽고 있었다.

### 1. (고쳤다, 배포 필요) 차단해도 그 사람의 댓글 알림은 그대로 왔다

자세한 것은 4번 항목에 적었다. 요점:

- 앱은 차단한 사람의 글·댓글을 **화면에서 거른다**(목록·댓글·투표 화면 모두 확인했다)
- `onCommunityCommentCreated`는 차단 목록을 보지 않아 **알림 문서와 FCM 푸시가 그대로 갔다**
- 알림을 저장·발송하기 직전에 받는 사람의 `blockedUserIds`를 보고 건너뛰게 했다.
  판단은 `communityBlock.ts`의 순수 함수로 갈라 Firebase 없이 시험한다(시험 5개)
- **배포가 필요하다.** '배포 필요'에 명령까지 적어 두었다. 급하지는 않다(커뮤니티 활동 0)

### 2. (내가 낸 흠을 고쳤다) 서버 시험 둘이 내가 지운 앱 파일을 읽고 있었다

**오늘 죽은 코드를 지우면서 서버 시험을 깨뜨렸다.** 이번에 `npm --test`를 돌려서야 알았다.

- `coinGrant.test.mjs`의 "앱의 상품 표와 값이 같다"가
  `lib/features/settings/more/data/coin_package.dart`를 읽었다 → 내가 지웠다(옛 결제 화면 묶음)
- `levelReward.test.mjs`의 "앱의 보따리 표와 값이 같다"가
  `lib/core/content/parrot_level.dart`를 읽었다 → 내가 지웠다(서버로 옮긴 옛 보상 계산)
- 둘 다 **"앱과 서버의 표가 어긋나지 않는지"**를 지키던 시험이다. 앱 표가 없어졌으니
  맞댈 상대가 사라졌다. 그래서 **뜻을 지키는 쪽으로 바꿨다**:
  이제 **"앱에 표가 다시 생기지 않았는지"**를 본다(`existsSync`가 false여야 한다).
  두 벌이 되면 한쪽만 고쳐 조용히 어긋난다 — 원래 막던 것이 그것이다
- **남는 한계**: 충전 상품 표의 맞댈 상대는 이제 **RevenueCat 대시보드**다. 시험이 읽을 수
  없으니 **손으로 확인해야 한다.** 값이 어긋나면 낸 돈과 받는 패롯이 달라진다
- **교훈**: `flutter test`만 돌리면 이런 것을 못 잡는다. **앱 파일을 지우면
  `functions/test`도 돌려야 한다**(`grep -r '\.dart"' functions/test`로 찾을 수 있다).
  지금 서버 시험이 읽는 앱 파일은 `practice_reward.dart` 하나뿐이고 **그것은 살아 있다**

### 3. 확인

- `functions`: `npm run build` 통과, `npm run lint` **오류 0**(경고 7은 전부터 있던 `any`),
  시험 **12개 파일 전부 통과**(fail 0)
- `flutter analyze` 깨끗. Dart 코드는 이번 반복에 한 줄도 안 고쳤으므로 `flutter test`는
  반복 60의 2,069개 통과가 그대로다

### 반복 63에서 할 것

- ASC가 열려 있으면 잰다. 서버 로그를 다시 훑는다
- 차단이 **알림 말고 또 어디서 새는지** 본다: 투표 종료 알림(`onVoteEndNotification`),
  답변 채택, 그리고 커뮤니티 밖(둘러보기 공유 문장의 글쓴이)

## 반복 63 (2026-11-27 21:3x) — 끝

차단이 또 어디서 새는지 셋을 짚었다. **한 군데 새고 있었고 고쳤다.**

### 1. (고쳤다) 차단해도 그 사람이 공유한 문장이 둘러보기에 그대로 보였다

- 커뮤니티는 차단한 사람의 글·댓글을 거르는데(`_blockedUserIds`),
  **둘러보기는 거르지 않았다.** `FirestoreSharedSentenceRepository._fetch`가
  공개·언어만 걸러서 가져왔다
- 차단이 한 화면에서만 들으면 반쪽이다. 괴롭히는 사람의 글을 계속 보게 된다
- 고친 것: `_fetch`가 보는 사람의 `users/{viewerId}.blockedUserIds`를 읽어
  **그 사람이 글쓴이인 문장을 뺀다.** 최신 목록과 인기 목록 둘 다 같은 자리를 지난다
- **못 읽거나 이상한 값이면 다 보여 준다**(전과 같다). 목록을 통째로 비우는 쪽보다 낫다.
  게스트(`viewerId`가 빈 값)는 읽지도 않는다
- **화면 쪽은 한 줄도 안 고쳤다.** 저장소가 거르므로 부르는 두 화면은 그대로다
- 시험 5개를 `shared_sentence_repository_test.dart`에 보탰다(최신·인기·안 차단한 경우·
  게스트·이상한 값). **거르는 줄을 지워 보면 둘이 실패하는 것을 확인했다**
- 앱 코드라 **배포할 것 없다**

### 2. 투표 종료 알림은 새지 않는다 (고칠 것 없다)

- 받는 사람은 **투표에 참여한 사람들**이고 `actorId`가 `"system"`이다.
  남이 나에게 한 일이 아니라 **내가 참여한 투표가 끝났다**는 알림이다
- 그래서 글쓴이를 차단했다고 막을 일이 아니다. 내가 표를 던져서 받는 것이다
- 남는 흠: 그 알림을 누르면 **차단으로 가려진 글**로 간다. 흐름 쪽 이야기라 6차에서는 안 본다

### 3. 답변 채택은 알림을 아예 만들지 않는다

`functions/src/questions.ts`의 `acceptAnswer`에 알림 코드가 없다. 샐 것이 없다.
(답변자가 채택됐다는 것을 못 듣는 것은 **빠진 기능**이고, 6차 범위가 아니다.)

### 4. 확인

`flutter analyze` 깨끗, `flutter test` **2,074개 통과**(반복 62의 2,069 + 새 시험 5).
`functions/`는 이번 반복에 안 고쳤다.

### 반복 64에서 할 것

- ASC가 열려 있으면 잰다. 서버 로그를 다시 훑는다
- 차단 쪽은 이걸로 셋(커뮤니티·알림·둘러보기)을 다 봤다. 남은 짝은
  **차단한 사람이 내 공유 문장을 가져가는 것**(`sentence_imports`)인데, 가져가는 쪽은
  막을 까닭이 약하다 — 재 보고 아니면 그렇게 적는다

## 반복 64 (2026-11-27 22:0x) — 끝

차단 쪽에 남은 자리 셋을 다 재 봤다. **고칠 것 없다.** 이걸로 차단 점검은 닫힌다.

### 1. 질문 답변도 차단을 본다 (이미 돼 있었다)

`question_view_screen.dart:633`이 `provider.isAuthorBlocked(answer.authorId)`로 재고,
차단한 사람의 답변은 **아바타·이름·본문·단추를 모두 가린다**(`차단한 사용자`로 적고
`Icons.block_rounded`를 띄운다). 게시판·투표 화면과 같은 꼴이다.

그래서 차단이 드는 자리는 이제 여섯이다: 글 목록, 댓글, **질문 답변**, 투표 화면,
둘러보기(반복 63에 고쳤다), 알림(반복 62에 고쳤다, 배포 대기).

### 2. 차단 목록을 쓰는 방식이 안전하다 (전체 배열을 되쓰지 않는다)

이 바퀴가 쭉 쫓던 '읽고-쓰기' 꼴이 여기 있는지 봤다. **없다.**

- `FirebaseUserService.blockUser`는 트랜잭션 안에서
  **`FieldValue.arrayUnion([id])`**를 쓴다. 배열을 읽어서 되쓰지 않는다.
  두 기기에서 동시에 차단해도 하나가 사라지지 않는다
- `addFcmToken`도 `arrayUnion`에 `merge: true`다. 같은 모양이다
- 바꾸는 칸이 `blockedUserIds`·`updatedAt`뿐이라 규칙도 통과한다
  (`users` update가 막는 것은 돈·구독 칸이다)

### 3. 가져가기(`sentence_imports`)는 막을 자리가 아니다

- 차단한 사람의 문장은 반복 63 뒤로 **목록에 아예 안 뜬다.** 그래서 가져갈 길이 사실상 닫혔다
- 이미 가져간 사본은 **내 `sentences` 문서**다. 내 것이 된 뒤에 그 사람을 차단했다고
  내 문장을 지우는 것은 데이터를 지우는 일이라 하지 않는다
- `sentence_imports`는 '가져갔다'는 표시(`users/{uid}/sentence_imports/{sharedId}`)일 뿐이고
  주인만 읽고 쓴다

### 4. 서버 로그

60줄에 예약 둘뿐이다(`onvoteendnotification` 44, `onexpiredquestionrefund` 16).
**돈·탈퇴·댓글 알림 모두 0건.** ASC는 세션이 끊겨 못 본다.

### 반복 65에서 할 것

- ASC가 열려 있으면 잰다. 서버 로그를 다시 훑는다
- **코드로 찾을 거리가 또 말라붙었다.** 차단·돈·장부·용량·백업·동기화·로그아웃·규칙·
  탈퇴까지 다 훑었다. 남은 것은 사용자 몫이다
  - ASC 네 걸음, 안건(탈퇴 때 파일 지우기, `users` 읽기, 클립 공개 주소, 백업 계정 섞임,
    저장 한도, 웹훅 잠김, 유료 전환, `AppLogger.w` → `.e`, 둘러보기 신고 단추)
  - **배포 대기 하나**: 차단한 사람의 댓글 알림 막기(반복 62)
- 새 거리가 없으면 **아무것도 고치지 않고 그렇게 적는다.** 없는 결함을 만들지 않는다

## 반복 65 (2026-11-27 22:3x) — 끝

**새로 찾은 결함이 없다. 아무것도 고치지 않았다.** 적어 둔 대로 없는 결함을 만들지 않는다.
대신 **오래된 기록 하나를 오늘 값으로 다시 쟀다.**

### 1. (다시 쟀다) 커밋 안 된 앵무새 작업이 빌드 130과 아직 맞는다

반복 15가 "올린 빌드에 커밋되지 않은 작업이 담겨 있다"고 적어 둔 자리다. 그 뒤로 사흘이
지났고 **그 사이 내가 커밋을 32개 쌓았으므로** 아직 맞는지 재 봤다.

- 다섯 파일(`nest_preview`·`stage_preview_screen`·`parrot_frames`·`pubspec.yaml`·새 GIF)의
  고친 때가 **11-25 23:43~23:50**이고, 아카이브는 **11-26 00:04**, ipa는 00:10이다.
  아카이브가 나중이다
- **그 뒤로 아무도 건드리지 않았다.** 오늘 커밋 32개 가운데 이 파일을 건드린 것이 없다
  (`git log 9e2a3665..HEAD -- <다섯 파일>`이 비어 있다)
- `pubspec.yaml`의 커밋 안 된 줄은 **에셋 한 줄뿐**이고 **버전은 그대로 `2.0.0+130`**이다
- 그래서 **지금 그대로 커밋하면 빌드 130과 맞는다.** 되돌리거나 131을 다시 만들 일이 없다.
  위 '빌드 130과 저장소가 어긋나 있다'에 적었다

### 2. 서버 로그

40줄에 예약 둘뿐이다(`onvoteendnotification` 28, `onexpiredquestionrefund` 12).
ASC는 세션이 끊겨 못 본다(로그인하지 않는다).

### 3. 지금 상태 (사용자가 돌아오면 볼 것)

- **오늘 고친 것 아홉**(반복 44·45·48·49·54·55·56·62·63). 여덟은 앱 코드라 배포할 것이 없고,
  **하나는 서버라 배포가 필요하다**(반복 62, 차단한 사람의 댓글 알림 막기)
- `flutter analyze` 깨끗, `flutter test` 2,074개 통과, `functions` 시험 12개 파일 통과
- **기기에서는 한 번도 돌려 보지 못했다.** 시뮬레이터를 쓰지 않기로 했고 기기가 없다
- 남은 것은 ASC 네 걸음과 안건 아홉이다

### 반복 66에서 할 것

- ASC가 열려 있으면 잰다. 서버 로그를 다시 훑는다
- 새 거리가 없으면 또 그렇게 적는다. **같은 자리를 다시 파지 않는다**

## 반복 66 (2026-11-27 23:0x) — 끝

**새로 찾은 것이 없다. 코드는 한 줄도 안 고쳤다.** 같은 자리를 다시 파지 않았다.
대신 **맨 위 '지금 남은 것'을 오늘 값으로 맞췄다** — 사용자가 돌아오면 그 칸을 먼저 볼 것이다.

- "제출까지 **두** 걸음"이라고 적혀 있었는데 아래에 걸음이 넷이다. **네 걸음으로 고쳤다**
- ASC 값은 **11-26에 본 것**이고 그 뒤로 세션이 끊겨 못 봤다는 것을 그 칸에 적었다.
  ✅들을 오늘 확인한 것으로 읽으면 안 된다
- 2번 걸음에 **약관도 같이 고쳐야 한다**를 넣었다(반복 53). 방침만 고치면 약관이 남는다
- '그 밖에' 칸을 새로 두어 **배포 대기 하나**, **앵무새 작업 커밋**,
  **오늘 고친 여덟은 다음 판에 나간다**를 모았다

서버 로그 30줄에 예약 둘뿐이다. ASC는 세션이 끊겨 못 본다.

### 반복 67에서 할 것

- ASC가 열려 있으면 잰다. 서버 로그를 다시 훑는다
- **새 거리가 없으면 아무것도 하지 않고 그렇게만 적는다.** 기록 다듬기도 이제 할 것이 없다

## 지켜보기 — **멈췄다 (2026-11-29 12:1x)**

**사용자가 루프를 껐다.** 30분 예약(`3f58a4ca`)을 지웠고 지금 예약된 것은 없다.
반복 140이 마지막 틱이다.

왜 껐나: 반복 64 이후 **코드에서 새로 고칠 거리가 나오지 않았다.** 70번 남짓이 모두
'바뀐 것 없다'였고, 남은 일은 모두 사용자 몫이다(ASC 네 걸음, 배포 하나, 앵무새 작업 커밋).
로그도 줄곧 같았다 — 예약 함수 둘만 돌고 오류·돈 함수·탈퇴가 0건이다.

**다시 켜려면**: `/loop 30m` 에 이 파일을 읽으라는 그 지시를 다시 주면 된다.
아래 '무엇을 보면 다시 움직이나'가 그대로 쓸모 있다.

## (멈춘 지켜보기의 마지막 값)

코드 점검이 닫혔고 ASC는 로그인이 안 되니, 할 수 있는 것은 **지켜보는 것**뿐이다.
30분마다 같은 것을 적어 파일을 늘리지 않으려고 **이 칸을 덮어쓴다.**
새 결함이나 사용자 쪽 변화가 보이면 그때 다시 `## 반복 N`을 연다.

**조용한 틱은 커밋도 덮어쓴다**(`git commit --amend`). 이 칸이 어차피 덮어써지니
30분마다 똑같은 커밋을 쌓지 않는다. 그래서 '지켜보기' 커밋 하나의 시각이 계속 움직인다 —
사라진 것이 아니다. 무엇이든 바뀌면 그때는 **새 커밋**을 만든다. 푸시하지 않았으므로
덮어써도 남에게 영향이 없다.

**마지막으로 본 때: 2026-11-29 12:0x (반복 140)**

| 보는 것 | 값 |
|---|---|
| 서버 로그 50줄 | 예약된 것만 돈다(`onvoteendnotification` 36, `onexpiredquestionrefund` 14).
  로그가 덮는 때는 11-29 10:35~11-29 12:05 KST |
| 돈이 오가는 함수 | **0건** (11-26 밤부터 쭉) |
| 탈퇴 | **0건** |
| 터진 함수 | **없다**(`error`·`exception`·`failed`가 한 줄도 없다) |
| ASC | **못 봤다.** 브라우저 세션이 끊겨 있고 로그인은 사용자 몫이다 |
| 저장소 | `dev`, 커밋 안 된 것은 **사용자의 앵무새 작업 여섯 가지뿐**. 푸시하지 않았다 |

**새 약관·방침 시행일 12-01까지 이틀 남았다** — 2번 걸음
(방침 주소·약관·App Privacy)과 1번 걸음(수동 배포)은 그 전에 끝내야 한다.

**04:00 KST에 자막 원본 청소가 돌았다**(반복 76에서 처음 봤다).
`[R2] caption-inputs cleanup: 0/0 removed` — 치울 것이 없었다. 하루 지난 음성 원본을
지우는 그 예약 함수가 **실제로 돌고 있다는 것**을 값으로 확인했다(7번 항목의 '공개 버킷에
사용자 음성이 남으면 안 된다'와 짝이다).

무엇을 보면 다시 움직이나

- **돈이 오가는 함수가 처음 불리는 때** — 그때가 5번 항목의 돈 결함들이 실제로 걸리는지
  보는 첫 기회다. 특히 구독 지급(`onSubscriptionEvent`)과 환전
- **터진 함수가 생기면** — 지금은 App Check 경고뿐이다
- **탈퇴가 처음 불리면** — 7번의 'R2 파일이 남는다'가 그때부터 실제로 쌓인다
- 사용자가 ASC에 로그인해 두면 네 걸음과 제출 상태를 잰다

---

## 반복 67 (2026-11-29 오후) — 끝

**사용자가 시켰다: "탈퇴하면 실제로 r2 클립도 지워지게 해야지".**
7번 항목과 안건에 61부터 적혀 있던 것이다. 배포가 필요하고 사용자 데이터를 지우는
코드라 그동안 사용자 결정으로 남겨 뒀다.

### 고친 것

`functions/src/accountDelete.ts` — `deleteAccount`가 Auth 계정을 지우기 **전에**
R2 파일을 지운다. 접두사 셋을 나열해 지운다:

- `users/{uid}/clips/` — 클립 영상·썸네일·`metadata.json`
- `users/{uid}/content-studio/` — 서버가 만든 생성 영상
- `caption-inputs/{uid}/` — 자동 자막 원본(음성이 들어 있다)

`functions/src/r2Client.ts` — `r2DeletePrefix(prefix)`를 더했다. 접두사 아래를
나열해 **한 번에 스무 개씩** 지우고 `{deleted, failed}`를 돌려준다. 묶음 크기는
`cleanupCaptionInputs`와 같게 맞췄다. S3는 없는 키를 지워도 성공으로 답하므로
다시 불러도 안전하다.

### 정한 것 셋 (이유가 있다)

1. **Auth 계정보다 먼저 지운다.** 계정을 지우면 앱이 다시 부를 수 없다. 파일을
   뒤에 두면 중간에 끊겼을 때 치울 주인이 사라진다. 원래 파일 맨 위에 적혀 있던
   "Auth를 맨 마지막에"와 같은 이유다
2. **파일 삭제가 터져도 탈퇴는 끝낸다.** 던지면 R2 설정이 어긋난 동안 **아무도
   탈퇴할 수 없다** — 지금보다 나쁘다. 지금 `deleteAccount`는 R2 없이도 도는데,
   시크릿을 걸면서 그 길이 새로 생긴다. 대신 못 지운 키를 `r2_orphans/{uid}`에
   적어 둔다. Auth 계정이 사라지면 그게 유일한 흔적이다
   - `r2_orphans`는 `firestore.rules`에 규칙이 없다. 포괄 규칙(`{document=**}`)도
     없으니 **앱에서는 읽지도 쓰지도 못한다**(직접 확인했다). Admin SDK만 쓴다
3. **공개 글 사진과 프로필 사진은 안 지운다.** `users/{uid}/` 를 통째로 지우면
   `posts/`와 `profile_*`까지 사라진다. 남아 있는 글이 그 주소를 박아 두고 있어
   (`post.authorAvatarUrl`, 글 본문 사진) **남의 화면에서 사진이 깨진다.** 글까지
   지우거나 글쓴이를 익명으로 바꾸는 것과 같이 정할 일이라 안건에 남겼다

### 옵션도 바꿨다

- `secrets: r2Secrets` — 없으면 R2 자격이 없어 런타임에서 삭제가 전부 실패한다
- `timeoutSeconds: 300` — 기본 60초로는 파일이 많을 때 나열과 삭제가 중간에 끊긴다

### 잰 것

- `npm run build` 통과, `npm run lint` 오류 0(경고 7은 전부터 있던 `contentStudioAi.ts`의 `any`)
- `npm run test:all` **203개 전부 통과**(전에는 196개). 새 테스트 7개:
  `functions/test/accountDeleteR2.test.mjs`
- **일부러 망가뜨려 테스트가 잡는지 확인했다.** 넷 다 잡았다:
  - 접두사를 `users/{uid}/` 통째로 바꿈 → 잡힘
  - `secrets: r2Secrets` 뺌 → 잡힘
  - R2 실패 때 던지게 함 → 잡힘
  - R2 삭제를 Auth 삭제 뒤로 옮김 → 잡힘

### 확인하지 못한 것

- **실제로 R2에서 지워지는지는 못 봤다.** 배포하지 않았고, 테스트는 실제 버킷을
  부르지 않는다(시크릿이 필요하다). 접두사·순서·실패 처리만 쟀다
- 기기에서 탈퇴를 눌러 보지 않았다
- 1.0.5로 탈퇴한 사람의 파일은 이걸로 안 지워진다. 그 판에는 이 콜러블이 없다.
  고아 치우는 예약 함수가 필요하다(안건 3번)

### 남은 것

**배포해야 돈다.** '배포 필요'에 적었다. 반복 62의 댓글 알림과 한 번에 내도 된다.

---

## 반복 67 덧붙임 — 배포했다 (2026-11-29 14:36 KST)

사용자가 "배포하자"고 했다. 반복 62의 댓글 알림과 한 번에 냈다.

```
npx -y firebase-tools@latest deploy --only functions:onCommunityCommentCreated,functions:deleteAccount --project parrokit-45126
```

`Deploy complete!`, 둘 다 `Successful update operation.`

| 잰 것 | 값 |
|---|---|
| `deleteAccount` 리비전 | `deleteaccount-00002-wap`, `state: ACTIVE` |
| `updateTime` | `2026-11-29T05:36:37Z` (14:36 KST) |
| 메모리·시간 | `512Mi`, `timeoutSeconds: 300` |
| 시크릿 | `R2_ACCESS_KEY_ID`·`R2_SECRET_ACCESS_KEY`, 둘 다 `version: 1` |
| 시작 검사 | `Default STARTUP TCP probe succeeded after 1 attempt` |
| `onCommunityCommentCreated` | v1, asia-northeast3, `updateTime 2026-11-29T05:36:35Z` |
| 터진 것 | 없다 |

시작 검사를 통과한 것이 중요하다. `accountDelete.ts`가 새로 `r2Client`를 불러오므로
모듈 불러오기에서 터질 수 있었다. 안 터졌다.

### 배포 전에 본 것 (firebase-deploy-check 지침대로)

- `npm run build` 통과, `npm run lint` 오류 0(경고 7은 전부터 있던 `contentStudioAi.ts`의 `any`)
- `npm run test:all` 203개 전부 통과
- **컴파일 결과를 직접 봤다**: `functions/lib/accountDelete.js`에 `r2DeletePrefix`,
  `r2_orphans`, `users/${uid}/clips/`가 실제로 들어 있다. 주석만 있는 것이 아니다
- `engines.node`는 `22`다(지원 중)
- `.env.parrokit-45126`에 `R2_ACCOUNT_ID`·`R2_BUCKET`·`R2_PUBLIC_BASE_URL`이 다 있다.
  배포가 값을 물어보며 멈추지 않았다

### 확인하지 못한 것

- **실제로 탈퇴를 눌러 R2에서 지워지는 것은 못 봤다.** 로그에 `deleteAccount` 호출은
  여전히 **0건**이다. 함수가 돈다는 것만 확인했고, 지운다는 것은 확인하지 못했다
- 확인하려면 버린 계정으로 클립 하나를 올린 뒤 탈퇴하고, 그 공개 주소가 404가 되는지
  보면 된다. 기기가 필요해 사용자 몫이다

### 곁딸린 것

이제 `deleteAccount`도 R2 키를 들고 있다. 시크릿이 `version: 1`로 박혀 있어서,
7번 항목의 **R2 토큰을 바꿀 때 이 함수까지 다시 배포해야** 새 버전을 쓴다.

---

## 반복 68 (2026-11-29 오후) — 끝

**사용자가 시켰다.** "확인해야 할 것 중에 코드로 고칠 게 없나"를 물어서, 서버만
고치면 **지금 심사에 올라가 있는 빌드 130에도 먹히는 것**을 가려 드렸다. 그중
첫째(고아 R2 파일 치우기)를 만들라고 했다.

### 왜 필요한가

반복 67이 `deleteAccount`에서 R2 파일을 지우게 했다. 그래도 두 구멍이 남았다.

1. **1.0.5로 탈퇴한 사람.** 그 판에는 `deleteAccount` 콜러블이 없다. 앱이 문서를
   지우고 Auth 계정을 지웠으니 **파일만 남아 있다**
2. **탈퇴 중에 R2 삭제가 터진 경우.** 반복 67은 탈퇴 자체를 막지 않고 못 지운 키를
   `r2_orphans/{uid}`에 적어 두는데, 그걸 읽어 다시 지우는 것이 없었다

### 만든 것

- **`functions/src/userObjects.ts`** (새 파일, 순수 함수뿐). 한 사람 몫의 R2 객체가
  어디에 있는지를 **한 군데에만** 적어 둔다. `userObjectPrefixes`를 반복 67의
  `accountDelete.ts`에서 여기로 옮겼다. 지우는 쪽이 둘(탈퇴·고아 청소)이 됐으니
  목록이 두 벌이 되면 한쪽만 고쳐 조용히 어긋난다. `accountDelete.ts`는 이 이름을
  다시 내보내서(`export {userObjectPrefixes}`) 반복 67의 테스트가 그대로 돈다
  - `uidOfKey(key)`: 키에서 사람을 읽는다. 우리 모양이 아니면 null
  - `sweepTargets(keys)`: 치울 수 있는 것만 사람별로 묶는다
- **`functions/src/r2Orphans.ts`** (새 파일). `cleanupOrphanUserObjects`가
  **매일 04:30 KST**에 돈다(자막 원본 청소가 04:00에 끝난 뒤다)
- **`functions/src/r2Client.ts`**: `r2DeleteKeys(keys)`를 뽑았다.
  `r2DeletePrefix`가 이제 그것을 쓴다. 묶음 크기(스무 개)는 한 군데서 온다

### 되돌릴 수 없는 삭제라, 모르는 쪽은 전부 '건드리지 않는다'로 뒀다

**무엇을 '주인 없음'으로 보나 — 둘 다 없을 때만이다.** `users/{uid}` 문서가 없고
**그리고** Auth 계정도 없을 때. 문서만 보고 지우면 가입은 했는데 문서가 아직 안
만들어진 사람, 읽기가 한 번 실패한 사람의 파일이 날아간다.

- Auth 오류 중 **`auth/user-not-found`만** '없다'로 센다. 권한·네트워크 오류를
  '없다'로 보면 **살아 있는 사람의 파일이 날아간다**
- 문서 읽기나 Auth 읽기가 터지면 `accountGone`이 던지고, 부르는 쪽은 그 사람을
  **건너뛴다**(`skipped`로 센다). 지우지 않는다
- 지우는 범위는 `userObjects.ts`의 접두사뿐이다. **공개 글 사진과 프로필 사진은
  애초에 담기지 않으므로 이 함수가 지울 수 없다**
- **한 번에 200명까지만** 본다(`MAX_UIDS_PER_RUN`). 시간 때문이기도 하지만,
  버그가 생겼을 때 번지는 범위를 끊으려는 쪽이 더 크다. 넘으면 다음 차례로 간다
- `r2_orphans/{uid}` 기록은 **그 사람 것을 하나도 실패 없이 다 지운 뒤에만** 치운다

### 잰 것

- `npm run build` 통과, `npm run lint` 오류 0(경고 7은 전부터 있던 `contentStudioAi.ts`의 `any`)
- `npm run test:all` **218개 전부 통과**(전에는 203개). 새 테스트 15개:
  `functions/test/r2Orphans.test.mjs`
  - `accountGone`은 **가짜 Firestore·Auth를 끼워 실제로 돌려** 봤다(소스 읽기가 아니다):
    문서 살아 있음 / Auth 살아 있음 / 둘 다 없음 / 다른 Auth 오류 / 문서 읽기 실패
- **일부러 망가뜨려 테스트가 잡는지 확인했다. 일곱 가지 중 처음엔 하나를 못 잡았다**
  - 잡은 것: 아무 Auth 오류나 '떠났다'로 봄 / Auth 검사 건너뜀 / 사람 수 상한 제거 /
    접두사 걸러내기 제거 / '떠났나' 검사 자체를 뺌
  - **못 잡은 것**: 주인을 확인 못 한 catch에서 `continue` 대신 `gone = true`로 바꾼 것.
    내 시험이 블록 전체에서 `continue`만 찾았는데, 그 블록에는 `if (!gone) continue;`가
    같이 들어 있어서 그냥 통과했다. **catch 블록만 떼어 보고 `gone =`이 없는지**
    보도록 고쳤다. 고친 뒤 다시 망가뜨려 보니 잡혔다

### 확인하지 못한 것

- **실제 버킷에 대고 돌려 보지 않았다.** 배포 전이고, 테스트는 R2를 부르지 않는다
- 버킷을 **읽기만** 해서 접두사가 실제 키와 맞는지 보려 했는데, R2 키를 읽는 명령이
  거부됐다. 사용자가 `cd functions && node scripts/recount_clip_storage.mjs`를
  돌리면 같은 것을 볼 수 있다(고치지 않고 보기만 한다)
- 1.0.5로 탈퇴한 사람이 실제로 몇 명인지 모른다. 로그의 `deleteAccount` 호출은 0건이고,
  1.0.5는 그 함수를 안 부르므로 **로그로는 알 수 없다**

### 곁들여 안건 하나를 닫았다

"**지급을 서버로 옮길지** — 아직 유효한지 다시 확인해야 한다"가 안건에 있었다.
쟀고, **이미 끝나 있었다.** `grantPracticeReward`는 서버 콜러블이고 앱이 그것을
부른다. 앱에 남은 직접 쓰기(`addCrackers`)는 **부르는 곳이 한 군데도 없는 죽은
코드**다. 규칙도 `crackers`·`parrots` 업데이트를 막고 있다. 자세한 것은 안건에 적었다.

---

## 반복 68 덧붙임 — 배포했다 (2026-11-29)

사용자가 "배포하자"고 했다.

```
npx -y firebase-tools@latest deploy --only functions:cleanupOrphanUserObjects --project parrokit-45126
```

`Deploy complete!`,
`functions[cleanupOrphanUserObjects(us-central1)] Successful create operation.`

| 잰 것 | 값 |
|---|---|
| 세대·지역 | `gcfv2`, us-central1 |
| 메모리·시간 | `512MiB`, `timeoutSeconds: 540` |
| 시크릿 | `R2_ACCESS_KEY_ID`·`R2_SECRET_ACCESS_KEY` 둘 다 붙음 |
| 켠 API | `cloudscheduler.googleapis.com` |
| 터진 것 | 없다 |

### 확인하지 못한 것

- **Cloud Scheduler 작업 자체는 못 읽었다.** 이 맥에 `gcloud`가 없고,
  `functions:list --json`은 `scheduleTrigger`를 안 준다(기존 예약 함수 둘도
  그 칸이 비어 있다). 배포가 스케줄러 API를 켠 것과 `create` 성공만 봤다
- **04:30 KST에 실제로 도는지는 내일 로그로 봐야 한다.**
  `cleanupCaptionInputs`를 04:00에 확인했던 것과 같은 방법이다.
  볼 것: `[R2] orphan sweep: 사람 N명 봄, 떠난 사람 N명, …`
- **첫 실행에서 무엇이 지워질지 모른다.** 1.0.5로 탈퇴한 사람이 몇 명인지 알 길이
  없다(그 판은 `deleteAccount`를 안 부르므로 로그에 안 남는다). 첫 로그의
  '떠난 사람' 수가 그 답이다

### 지금 서버에 도는 예약 함수는 셋이다

- `onVoteEndNotification` (투표 종료)
- `onExpiredQuestionRefund` (질문 만료 환불)
- `cleanupCaptionInputs` (자막 원본 청소, 04:00 KST)
- `cleanupOrphanUserObjects` (고아 R2 파일, 04:30 KST) ← 새로 넣었다

넷이다. 위 줄의 '셋'은 반복 61까지의 값이었다.

---

## 반복 69 (2026-11-29 오후) — 끝

**사용자가 물었다**: "저번에 크래커 받을 때 하루 제한 이상으로 받았던 적 있는데,
이거는 버그가 아니야?"

### 쟀다 — 지급은 버그가 아니다

`functions/src/practiceReward.ts:181`이 **한 트랜잭션 안에서** 장부를 읽고 쓴다.
`applyCaps`가 남은 자리만큼만 깎아 주고, 장부를 올린 **뒤에만** 지급한다
(`applyLedger`). 동시에 두 번 불러도 트랜잭션이 다시 돈다.
**연습 보상이 상한을 넘는 길은 없다.**

틀리는 방향은 **반대쪽뿐이다**: 장부는 올랐는데 `applyLedger`가 멱등으로 걸러지면
자리만 먹고 못 받는다. 사용자가 말한 것과 반대라 이번 건과는 무관하다.

### 넘어 보인 까닭 둘

**① 하루 상한은 레벨에 따라 오르는데 글귀는 300으로 고정이었다.**
서버는 `300 + 20 × (레벨 − 1)`, 최대 600으로 끊는다(5차 566). 앱에도 같은 식
(`rewardDailyCapFor`, `lib/core/content/practice_reward.dart:51`)이 있었지만
**부르는 곳이 한 군데도 없었다.** 화면에 보이는 단 하나의 상한 글귀
(`word_collection_preview.dart`, 단어 복습을 마친 자리)가 늘 300을 말했다.
**레벨 6인 사람은 400을 받고 나서 "오늘은 300개까지예요"를 본다.**

**② 레벨 보따리는 그 상한 밖이다.** `claimLevelReward`는 고정 표에서 주고
(평생 4,900) 연습 장부를 건드리지 않는다. 연습도 하고 레벨도 오른 날은 그날 받은
합이 300을 넘는다 — 설계대로다. 질문 채택 크래커도 상한 밖이지만 그건 질문 올린
사람에게서 **옮겨 오는 것**이라 새로 만들어지지 않는다.

### 고친 것 (앱 코드다 — 빌드 131에만 들어간다)

- `lib/core/content/practice_reward.dart`
  - `RewardGrant.dailyCap` — 이번에 쓰인 하루 상한을 싣는다
  - `RewardCap.limitFor({dailyCap})` — 하루만 그 값으로 본다. 옛 `limit`은
    `limitFor()`로 남겨 뒀다(부르는 자리가 깨지지 않는다)
  - `practiceRewardCappedMessage(cap, {dailyCap})`, `practiceRewardCapSummaryFor({dailyCap})`
- `lib/core/state/practice_reward_grant.dart` — 이미 레벨을 알고 있으므로
  `dailyCap: rewardDailyCapFor(level)`을 실어 보낸다. **서버는 우리가 보낸 그
  레벨로 상한을 정하니 같은 식이면 같은 값이다**
- `word_collection_preview.dart` — 그 값을 state에 들고 글귀에 넘긴다

**서버는 안 고쳤다.** 배포할 것이 없다.

### 잰 것

- `flutter analyze` **No issues found**
- `flutter test` **2,083개 전부 통과**(전에는 2,074개). 새 테스트 9개:
  `test/core/content/practice_reward_cap_text_test.dart`
  - 앱 식이 서버 상수와 맞는지도 본다(`functions/src/practiceReward.ts`를 읽어
    `REWARD_DAILY_CAP = 300`, `REWARD_DAILY_CAP_MAX = 600`, `20 * (`를 확인).
    **두 식이 갈라지면 글귀는 앱 값을 적고 지급은 서버 값으로 끊겨 더 틀린
    숫자를 보여 준다**
- **일부러 망가뜨려 다섯 가지를 확인했다. 다 잡혔다**: 글귀가 하루 상한을 다시
  무시 / `limitFor`가 하루를 안 바꿈 / 받아 오는 쪽이 상한을 안 실음 /
  화면이 안 넘김 / 앱 식을 서버와 다르게(20 → 30)

### 확인하지 못한 것

- **사용자가 그때 실제로 몇을 받았는지는 못 봤다.** `users/{uid}.practiceReward`를
  읽어야 하고 그 값에 닿을 수 없다. 레벨이 2 이상이었다면 ①로 설명된다
- 기기에서 재현하거나 고친 글귀를 눈으로 보지 않았다
- **빌드 130에는 안 들어간다.** 지금 심사에 올라가 있는 판은 그대로 300을 말한다

### 곁딸린 것 (고치지 않았다)

- 앱 `practice_reward.dart`에 옛 지역 장부(`RewardLedger`, `tightestOf`,
  `remaining`)가 남아 있는데 **쓰는 곳이 없다.** 서버로 옮기면서 남은 죽은
  코드다(짝이던 `practice_reward_store.dart`는 반복 55에서 지웠다)
- `RewardService.practiceReward`는 부를 때마다 **새 요청 id를 만든다.** 시간
  초과 뒤 다시 연습하면 앞의 지급이 보이지 않은 채로 또 받는다. 다만 **하루
  상한이 총량을 막고** 사용자가 손해 보는 쪽도 아니라서 급하지 않다

## 6차 반복 70 — 낱말을 고칠 수 있게 하고, 같은 결로 틀어진 곳을 훑었다 (2026-11-29)

사용자 요청: "일단 단어 철자 고치는 기능도 넣고, 불편할 만한 부분도 좀 찾아봐.
일관성 있게". 앞선 질문은 "이런 거는 알아서 못찾아내?"였다 — **못 찾은 게 아니라
이 점검의 틀(돈·데이터 유실·심사 반려·보안·배포)이 불편사항을 밖에 두고 있었다.**

### 1. 낱말 자체를 고칠 수 있게 했다

전에는 고치기 창이 뜻·발음·유의어·예문만 받았고, `MyWord.word`에 쓰는 길이 앱
전체에 없었다. 오타를 고치려면 지우고 다시 넣어야 했고, 그러면 `idFor`로 새 id가
생겨 **`WordReviewStore`에 쌓인 복습 기록(간격·맞힌 횟수)이 날아갔다.**

문장 쪽은 처음부터 글을 고칠 수 있었다(`MySentenceStore.update`, id를 그대로
둔다). **그쪽과 같은 결로 맞췄다.**

- `my_word_store.dart`
  - `MyWord.copyWith`에 `word`를 더했다
  - `saveEdits`가 `word`를 받는다. **id는 그대로 둔다** — 그래야 복습 기록이 산다
  - 반환을 `bool` → `WordEditResult{saved, duplicate, failed}`로 갈랐다. 이미 있는
    낱말은 다시 눌러도 안 되므로 저장 실패와 같은 말을 쓰면 계속 누르게 된다
  - 같은 언어에 같은 낱말이 있으면 막는다(`add`와 문장 `update`가 쓰는 것과 같은
    꼴: `id != id && 같은 언어 && 같은 글`). 대소문자는 `_normalize`로 접는다
  - `_freeId` — **고친 낱말이 옛 id를 들고 있으므로, 옛 낱말을 다시 넣으면 그
    id가 이미 쓰이고 있다.** 그대로 쓰면 한 id에 두 낱말이 되고 복습 기록을 둘이
    나눠 쓴다. 비어 있는 id를 고른다(서로 다른 낱말의 해시가 겹칠 때도 막는다)
  - 낱말은 비울 수 없다. 비우면 무엇을 외우는지가 사라진다
- `word_cloud_store.dart` — `setWord`. 규칙(`validWord`)은 `word`의 길이만 보므로
  update가 통과한다. **규칙 배포는 필요 없다**
- `word_edit_sheet.dart` — 낱말 칸(`edit-word-word-input`). 추가 시트와 같은
  차례(단어 → 뜻 → 발음)와 같은 길이(80자). 머리말은 '단어 고치기'로 바꿨다
  (전에는 낱말 자체를 제목으로 썼는데, 이제 그 자리는 입력칸이다)
- 자동 채우기가 **적는 중인 낱말**로 받는다. 오타를 고치고 바로 누르면 고친
  낱말의 뜻이 와야 한다
- `word_collection_preview.dart` — 상세 창이 고친 낱말을 바로 보여 준다(목록은
  `revision`을 듣지만 열려 있는 창은 아니다)

### 2. 같이 찾은 것 — 발음이 로그인 계정에서 사라졌다 (데이터 유실)

`word_cloud_store.dart`의 `add`가 **`pronunciation`을 안 올렸고**, `load`도 **안
읽었다.** 그래서 로그인 계정에서는:

- 추가할 때 적은 발음이 서버에 아예 올라가지 않았다
- `setPronunciation`으로 고쳐 넣어도, 다시 읽을 때 빈 값이 됐다

규칙(`validWord`)은 처음부터 이 칸을 받고 있었다. 기기에만 두는 게스트는 멀쩡했다
(`MyWord.toJson`에는 있다). 두 줄을 더해 고쳤다.

### 3. 훑어서 **멀쩡했던** 것 (적어 둔다 — 다시 찾지 않게)

- 서버에 쓰는 칸과 읽는 칸 맞대기: `sentence_cloud_store.dart`는 어긋난 데가
  없다(`likeCount`·`ownerId`·`visibility`는 조회에만 쓰는 것이 맞다). 나머지
  Firestore 파일은 쓰는 쪽과 읽는 쪽이 다른 파일이라 이 방법으로는 못 가린다
- 앱 입력칸 길이 ↔ `clip*` 함수 ↔ `firestore.rules`가 셋 다 같다
  (80 / 200 / 200 / 300 / 300, 예문 10개, 유의어 10개, 주제 40)
- 문장 고치기 창에도 자동 채우기가 있다(단어는 5차 470에 더했다)
- 추가 시트와 고치기 시트의 칸이 이제 같다

### 4. 남은 불편 (고치지 않았다)

- **단어·문장의 언어를 못 고친다.** 영어 탭에서 일본어 낱말을 저장하면 영어로
  들어가고, 옮기려면 지우고 다시 넣어야 한다 — 이번에 고친 것과 **같은 종류의
  불편이고, 같은 종류의 손실(복습 기록)이 따른다.** 다만 언어는 목록·복습·읽어
  주기가 모두 기준으로 쓰는 값이라 범위가 더 크다
- 고치기 시트의 예문 칸만 `300`을 숫자로 적는다(`exampleMaxLength`를 안 쓴다).
  추가 시트도 같다. 상수를 고칠 때 칸이 따라오지 않는다

### 잰 것

- `flutter analyze` **No issues found**
- `flutter test` **2,094개 통과 / 1개 실패**. 실패는
  `tts_voice_load_test.dart: 응답이 없으면 기다리다 끝나지 않고 실패로 바뀐다`
  — **이 변경과 무관하다.** 그 파일만 따로 돌리면 통과한다(15초 실제 대기가
  전체 실행 부하에서 밀린다). 전에는 2,083개였고 새 테스트가 12개다:
  `test/core/content/word_rename_test.dart`
- **일부러 망가뜨려 일곱 가지를 확인했다**: 기기 경로가 낱말을 안 바꿈 /
  중복을 안 막음 / 빈 낱말을 받음 / id가 겹치게 둠 / 대소문자를 가림 /
  서버가 발음을 다시 안 읽음 / 창이 적는 중인 낱말을 안 보냄
  - **일곱째가 처음엔 살아남았다.** 파일 전체에서 `word: _word.text`를 찾았더니
    창을 닫을 때 쓰는 다른 자리가 걸려 통과했다. `saveEdits(` 호출 안만 보도록
    좁히고 다시 확인했다. 지난 반복과 **같은 실수**다 — 원본을 읽는 테스트는
    범위를 좁혀야 한다

### 확인하지 못한 것

- **기기에서 눈으로 보지 않았다.** 낱말을 고치고 복습 기록이 남는지, 중복 글귀가
  뜨는지 실제로 해 보지 않았다
- **로그인 계정의 발음 고침은 서버를 거친다.** 가짜(FakeWordCloud)로만 재 봤고,
  실제 Firestore에 `word`·`pronunciation` update가 통과하는지는 안 해 봤다.
  규칙을 읽어 통과할 것이라고 판단했다
- **이미 올라간 문서의 발음은 여전히 비어 있다.** 이 고침은 앞으로 저장하는
  것부터다. 옛 문서를 채우는 손질은 하지 않았다
- **빌드 130에는 안 들어간다.** 131 몫이다

## 6차 반복 71 — 언어도 고칠 수 있게 했다 (단어·문장 둘 다) (2026-11-29)

사용자 요청: "언어도 고치기". 반복 70에서 '남은 불편'으로 적어 둔 것이다.

낱말과 문장은 **보고 있던 언어 탭으로 저장된다**(`AddWordSheet`에 그 탭의
언어가 들어간다). 영어 탭에서 일본어 낱말을 넣으면 영어로 들어가고, 옮기려면
지우고 다시 넣어야 했다 — **반복 70에서 고친 것과 같은 종류의 손실**(복습·연습
기록이 id에 묶여 있다).

### 고친 길 (단어·문장을 같은 결로)

- 둘 다 **id는 그대로 둔다.** 그래야 기록이 따라온다
- 둘 다 **옮기려는 언어**에 같은 글이 있으면 막는다(옮기기 전 언어가 아니다)
- 둘 다 **아는 언어가 아니면 옮기지 않는다**

`knownLearningLanguage`를 `learning_languages.dart`에 새로 뒀다.
**`learningLanguageFor`를 저장에 쓰면 안 된다** — 모르는 이름이 오면 말없이 첫
언어(영어)로 돌려주므로, 그걸 저장하면 사용자가 고르지도 않은 언어로 옮겨 간다.
가리기만 하는 것을 따로 둔 까닭이다.

- `my_word_store.dart` — `saveEdits(language:)`, `copyWith(language:)`
- `word_cloud_store.dart` — `setLanguage`
- `my_sentence_store.dart` — `update(language:)`. 전에는 `before.language`를
  그대로 썼다
- `sentence_cloud_store.dart` — `update`가 `language`도 쓴다. **공개한 문장이면
  둘러보기에서도 그 언어로 옮겨 간다**(`SharedSentenceRepository`가 같은
  컬렉션을 언어로 걸러 읽는다). 잘못 들어간 것을 바로잡는 것이 맞다
- `sentenceEditBlockedReason`에 `language`를 더했다. **이걸 안 세면 언어만
  바꿨을 때 '바뀐 것이 없어요'가 뜨고 옮길 수 없다**
- 두 고치기 창에 `LearningLanguagePicker(compact: true)` — 보관함 필터 줄과
  같은 고르개다
- 단어 상세가 **고친 언어로 읽어 준다.** 영어 목소리로 일본어를 읽으면 엉뚱하게
  들린다. 옮기면 `'<언어>로 옮겼어요.'`를 적는다 — 보던 탭에서 사라지므로
  아무 말이 없으면 지워진 줄 안다
- 자동 채우기도 고른 언어로 받는다

### 겪은 것 — 시트에 한 줄을 더했더니 단추가 밀려났다

언어 고르개를 본문 첫 줄에 뒀더니 `word_example_fill_test`의 세 가지가 깨졌다.
시트가 한 줄 길어져 작은 화면(시험 화면 800x600)에서 예문 단추가 접히는 자리로
밀려나고, 누르는 시늉이 아무것도 맞히지 못했다(`warnIfMissed`).

**시험을 고치지 않고 자리를 옮겼다** — 머리줄의 제목 옆에 두면 세로를 더 쓰지
않는다. 시험을 스크롤하게 고치면 실제 작은 화면에서도 단추가 접힌 채로 남는다.

### 잰 것

- `flutter analyze` **No issues found**
- `flutter test` **2,106개 전부 통과**(반복 70 뒤 2,095개 중 1개는 TTS 쪽
  흔들림이었는데 이번 실행에서는 그것도 통과했다). 새 테스트 11개
  (단어 6, 문장 5)
- **일부러 망가뜨려 열한 가지를 확인했다. 다 잡혔다**
  - 단어: 기기 경로가 언어를 안 바꿈 / 중복을 옮기기 전 언어로 봄 / 모르는
    언어도 받음 / `knownLearningLanguage`를 `learningLanguageFor`로 구현 /
    창이 옛 언어를 보냄 / 읽어 주기가 옛 언어로 읽음
  - 문장: 기기 경로가 언어를 안 바꿈 / 중복을 옮기기 전 언어로 봄 / 모르는
    언어도 받음 / 언어만 바뀐 것을 안 셈 / 창이 옛 언어를 보냄

### 반복 70의 발음 빠짐을 **시험이 적어 두고 있었다**

`word_cloud_store_test.dart`의 '저장한 문서는 firestore.rules validWord가
검사하는 필드와 createdAt을 갖는다'가 **`pronunciation` 없는 칸 목록을 기대값으로
박아 두고 있었다.** `validWord`는 처음부터 그 칸을 받는데, 시험이 빠진 그대로를
굳혀 놓아 아무도 눈치채지 못했다. 이번에 기대값을 고쳤다.

**교훈: "서버 규칙이 검사하는 칸"을 손으로 베껴 적은 목록은, 규칙과 맞는지
확인해 주지 않는다.**

### 확인하지 못한 것

- **기기에서 눈으로 보지 않았다.** 언어를 옮기고 탭에서 사라지는지, 알림이
  뜨는지, 읽어 주기 목소리가 바뀌는지 실제로 해 보지 않았다
- **실제 Firestore에 `language` update가 통과하는지 안 해 봤다.** 규칙을 읽어
  판단했다(주인 분기는 ownerId·authorId·likeCount·importCount·visibility만
  묶어 두고 `language`는 묶지 않는다). 가짜 Firestore로는 칸이 쓰이는 것까지만
  확인했다
- **공개한 문장의 언어를 옮기면 둘러보기에서 남들에게 어떻게 보이는지** 안 해
  봤다. 코드로는 그 언어 목록으로 옮겨 가는 것이 맞다
- **빌드 130에는 안 들어간다.** 131 몫이다

### 곁딸린 것 (고치지 않았다)

- `MySentenceStore.update`의 `pronunciation`·`translation`이 **기본값 `''`다.**
  둘을 빼고 부르면 적어 둔 발음과 뜻이 말없이 지워진다. 지금 부르는 자리는
  셋 다 넘기므로 사고는 안 나지만, 지뢰다. `language`는 `required`로 뒀다

## 6차 — 주인이 사라진 닉네임 선점을 치운다 (`cleanupOrphanNicknames`)

사용자가 "할게 왜 없어"라고 했다. 맞다. 리팩터링 잡의 거리 목록이 비었을 뿐,
**사람들이 지금도 겪는 것**이 남아 있었다.

`isNicknameAvailable`은 `nicknames/{닉네임}` 문서가 **있는지만** 본다. 그래서
문서가 남으면 그 닉네임은 **아무도 다시 쓸 수 없다. 본인이 다시 가입해도 못
쓴다.** 구멍 둘:

1. **1.0.5로 탈퇴한 사람.** 그 판에는 `deleteAccount` 콜러블이 없었다. 앱이
   문서와 Auth 계정만 지웠으니 닉네임 선점만 남아 있다
2. **닉네임 바꾸기가 중간에 끊긴 경우.** 새 닉네임을 선점한 뒤 계정이 사라지면
   그 선점이 주인 없이 남는다

지금 판(2.0.0)의 `deleteAccount`는 탈퇴할 때 선점을 푼다. 그러니 이 함수는
**이미 남아 있는 것**을 치우는 몫이다.

### 무엇을 '주인 없음'으로 보나

`r2Orphans`의 `accountGone`을 **그대로 다시 쓴다.** `users/{uid}` 문서가 없고
**그리고** Auth 계정도 없을 때만. 하나라도 살아 있으면 건드리지 않는다.
`auth/user-not-found`만 '없다'로 세고, 권한·네트워크 오류는 던져서 부르는 쪽이
'모른다'로 보고 건너뛴다. 되돌릴 수 없는 삭제라 **모르는 쪽은 전부 '건드리지
않는다'로 둔다.**

- uid가 없거나 글자가 아닌 문서도 건너뛴다
- 한 사람을 확인 못 해도 **나머지는 본다**(전체를 접으면 영영 안 치워진다)
- 같은 uid를 가리키는 선점이 여럿이면 판단은 한 번만 하고 다 풀어 준다
- 한 번에 300개까지. 상한을 두는 이유는 **버그가 번지는 범위**다
- `every day 04:45 Asia/Seoul`. R2 청소(04:30, 최대 540초)와 겹치지 않는다

### 일부러 하지 않은 것

**이름이 어긋난 선점(`users/{uid}.displayName`과 다른 닉네임)은 보지 않는다.**
`mergeAppUser`가 Auth의 displayName을 먼저 믿으므로 Firestore 쪽이 한 발 늦을
수 있고, 그걸 '버려진 것'으로 보면 **지금 쓰는 사람의 닉네임을 빼앗는다.**
테스트가 `displayName`이라는 글자가 소스에 없는 것까지 지킨다.

### 파일

- `functions/src/nicknameOrphans.ts` (새로)
- `functions/src/index.ts` — export 한 줄
- `functions/package.json` — `test:nicknames`
- `functions/test/nicknameOrphans.test.mjs` (새로, 15개)

### 검증

- `npm run build`, `npm run lint` 통과(경고 7개는 `contentStudioAi.ts`의
  기존 것)
- `node --test test/nicknameOrphans.test.mjs` 15개 통과
- 이웃 테스트 24개(`lazyLoaders`·`r2Orphans`·`accountDeleteR2`) 통과
- 일부러 망가뜨려 테스트가 잡는지 봤다(6가지): 산 사람도 고르게 / 확인 못 한
  것을 떠난 것으로 / uid 빈 값도 고르게 / 상한 무시 / 같은 사람 매번 다시 읽기
  / R2와 같은 시간에 돌리기 — **6가지 다 잡혔다**

### 확인하지 못한 것

- **배포하지 않았다.** 스케줄 함수는 배포해야 돈다. 배포는 사용자 몫이다:
  `npx -y firebase-tools@latest deploy --only functions:cleanupOrphanNicknames --project parrokit-45126`
- **실제 Firestore에서 돌려 보지 않았다.** 가짜 store·auth를 끼운 테스트와
  소스 읽기로만 확인했다. 실제로 몇 개가 남아 있는지도 모른다
- 앱에 보이는 변화는 없다. 빌드 131과 무관하게 서버 쪽만 바뀐다
