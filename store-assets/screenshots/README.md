# App Store 스크린샷 (2026-11-26, 10장)

**크기: 1206 × 2622.** ASC의 `iPhone with Dynamic Island (medium display)` 칸이
받는 크기다. 1320×2868로 만들었다가 거절당해 고쳤다(아래 참고).

App Store Connect의 **App Previews and Screenshots**에 올릴 이미지입니다.
크기는 **1206 × 2622**입니다.

| 폴더 | 내용 |
|---|---|
| `raw/` | 기기 화면 그대로 (1320 × 2868, 시뮬레이터 원본) |
| `captioned/` | **올릴 것.** 1206 × 2622. 문구를 얹고 기기 테두리를 두른 것 |
| `alt-1320/` | 같은 그림의 1320 × 2868판. 지금 칸에서는 안 받는다 |

둘 중 하나만 고르세요.

## 순서

| 파일 | 화면 | 문구 |
|---|---|---|
| `01-home` | 홈 | 좋아하는 영상이 / 나만의 교재가 됩니다 |
| `02-captions` | 클립 자막 | 영상에 자막이 / 저절로 붙어요 |
| `03-shadowing` | 따라 말하기 | 한 문장씩 듣고 / 소리 내어 따라 말해요 |
| `04-add-sentence` | 문장 추가 | 한 칸만 적으면 / 나머지는 AI가 |
| `05-study-start` | 학습하기 | 따라 말할지, / 반복해 들을지 |
| `06-clips` | 클립함 | 영상은 폴더에 / 정리해 둬요 |
| `07-sentences` | 문장함 | 내 문장이 / 차곡차곡 쌓여요 |
| `08-review` | 단어 복습 | 잊을 때쯤 / 다시 물어봐요 |
| `09-community` | 커뮤니티(문장) | 남의 문장도 / 내 것으로 |
| `10-wallet` | 더보기(패롯·크래커) | 패롯으로 / AI 기능을 써요 |

**애플이 받는 최대 장수(10장)를 꽉 채웠다.** 줄이려면 뒤에서부터 빼면 된다.

**2026-12-09에 열 장 모두 다시 찍었다**(아이폰 17 Pro Max 시뮬레이터, 상태 줄 9:41 고정,
글자 크기 '시스템'). `raw/` 파일 이름이 `captioned/`와 같아졌다. 한글은 붙여넣기로 넣어서
`04-add-sentence`도 시뮬레이터에서 찍었다.

`02-captions`가 가장 세다. 앱의 핵심인 자동 자막이 원문·발음·뜻 세 줄로 한눈에 보인다.
애플은 10장까지 받으니 앞 5~6장만 올려도 됩니다.

## 남은 흠 둘

- **클립 썸네일이 검다**(`02-captions`의 영상 칸, `06-clips`의 썸네일 넷).
  시험용 클립이 실제로 검은 영상이라 그렇다. **진짜 영상 하나만 제대로 넣고 다시 찍으면
  이 두 장이 훨씬 세진다.** 지금은 그대로 쓰기로 했다(사용자 판단)
- `02-captions`의 제목 줄에 클립 이름 `해야지해야지`가 보인다

## 뺀 것

- **단어장 목록** — 시험용 단어 `aaaa / ㅁㄴ`가 보인다. 대신 **단어 복습 화면**
  (`08-review`)을 넣었다. 그쪽이 더 낫다

## "File dimensions are invalid"가 왜 났었나 (2026-11-26, 해결)

처음에 **1320 × 2868**로 만들어 올렸다가 거절당했다. 6.9인치 크기라서 맞을 줄 알았는데
**지금 ASC의 칸이 다르다.**

올리는 칸이 `iPhone with Dynamic Island (medium display)`이고, 그 칸 아래 안내가
받는 크기를 적어 두고 있다.

> Supported sizes for app screenshots include **2556 × 1179px, 1179 × 2556px,
> 2622 × 1206px and 1206 × 2622px.**

1320 × 2868은 그 목록에 없다. 그래서 **1206 × 2622**로 다시 만들었다.
세로 비율이 거의 같아서(0.4600 대 0.4603) 찌그러짐 없이 줄었다.

- 올릴 것: **`captioned/` 열 장 (1206 × 2622)**
- `alt-1320/`은 1320 × 2868판이다. 나중에 칸이 바뀌면 쓸 수 있어 남겨 뒀다
- 다른 칸(iPhone Duo, iPad 13", Apple Watch)은 **안 채워도 된다.** 애플이
  "Screenshots will automatically scale down to smaller device sizes"라고 적어 둔다

## 다시 만드는 법

```bash
xcrun simctl io <시뮬레이터 UDID> screenshot --type=png <절대경로>.png
```

문구를 얹어 `captioned/`(1206)와 `alt-1320/`을 한 번에 만든다.

```bash
python3 store-assets/screenshots/caption_iphone.py store-assets/screenshots/raw store-assets/screenshots/captioned store-assets/screenshots/alt-1320
```

문구를 얹는 쪽은 이렇게 짰습니다.

- 캔버스 1320×2868, 바탕을 번갈아: 브랜드 파랑 `#0064FF` / 연파랑 `#F3F8FD`
- 글자색: 파랑 바탕엔 흰색, 연파랑 바탕엔 남색 `#0B2340`
- 제목 AppleSDGothicNeo Bold 96pt 두 줄, 아래 설명 Regular 46pt
- 기기 화면은 가로 84%, 흰 테두리 14px, 둥근 모서리, 아래로 흘려 보낸다

## 올리는 곳

App Store Connect → 앱 → 2.0.0 버전 → **App Previews and Screenshots** →
iPhone 6.9" Display.

구독 상품 8개의 **심사용 스크린샷은 이것과 다릅니다.** 실기기에서 찍은 구독 화면을
각 상품의 `Review Information` → `Screenshot`에 올립니다.
