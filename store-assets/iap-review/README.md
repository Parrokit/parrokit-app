# 구독 상품 심사용 스크린샷

App Store Connect의 **구독 상품 8개마다** 올려야 하는 사진입니다.
스토어 제품 페이지에 걸리는 스크린샷(`../screenshots/`)과는 **다른 것**입니다.

## 어디에 올리나

ASC → 앱 → Subscriptions → `Parrokit Subscription` → 상품 하나 열기 →
맨 아래 **`Review Information`** → **`Screenshot`** → `Choose File`

상품마다 따로 올려야 합니다. **8개 다 같은 사진을 써도 됩니다.**

| 상품 | Apple ID |
|---|---|
| `sub_light_monthly` | 6835832285 |
| `sub_pro_monthly` | 6835832640 |
| `sub_plus_monthly` | — |
| `sub_max_monthly` | — |
| `sub_light_yearly` | 6836726305 |
| `sub_plus_yearly` | 6836730139 |
| `sub_pro_yearly` | 6836731958 |
| `sub_max_yearly` | 6836733520 |

## 무슨 사진이어야 하나

**앱 안에서 구독을 사는 화면(Paywall)**입니다. 심사자가 "이 상품을 앱 어디서 파는지"를
보는 용도라, 단계와 값과 약관 링크가 보이면 됩니다.

`paywall.png` (920 × 2000) — 사용자가 실기기에서 찍어 보내 준 구독 화면입니다.
라이트·플러스·프로·맥스 네 단계와 값, 아래 '이용 약관 · 개인정보 처리방침 · 구매 복원'이
다 보입니다. 애플 최소 요건(640 × 920)을 넘습니다.

**다만 이것은 대화로 오면서 920 × 2000으로 줄어든 사본입니다.** 폰에 있는 원본
(1290 × 2796쯤)이 더 선명하니, 폰에서 바로 올릴 수 있으면 그쪽을 쓰세요.

## 왜 시뮬레이터로 못 찍나

시뮬레이터에서는 Paywall이 아예 안 뜹니다. 상품이 아직 `Prepare for Submission`이라
StoreKit이 아무것도 안 돌려주고, 그래서 RevenueCat offering에 패키지가 없습니다.
실기기 샌드박스는 심사 전 상품도 돌려주기 때문에 거기서는 뜹니다.

## 올린 뒤

상품마다 **`Add for Review`**를 누르고, 2.0.0 버전과 **같이 제출**합니다.
첫 구독은 새 앱 버전과 함께만 제출됩니다.
