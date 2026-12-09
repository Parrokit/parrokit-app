# App Store 스크린샷 — 아이패드 (2026-12-09)

**크기: 2064 × 2752.** App Store Connect의 아이패드 13인치 칸이 받는 크기다.
아이패드 프로 13인치(M5) 시뮬레이터에서 찍었다. 상태 줄은 9:41로 고정하고, 앱 글자 크기는
**'크게'**(1.15배)로 찍었다(사용자 요청 2026-12-09, 넓은 화면에서 글자가 작아 보여서).

| 폴더·파일 | 내용 |
|---|---|
| `raw/` | 기기 화면 그대로 (2064 × 2752) |
| `captioned/` | **올릴 것.** 문구를 얹고 기기 테두리를 두른 것 |
| `caption_ipad.py` | `raw/`에서 `captioned/`를 만드는 스크립트 |

문구와 순서는 아이폰판(`../README.md`)과 같다.

## 지금 있는 것: 8장

| 파일 | 화면 |
|---|---|
| `01-home` | 홈 (왼쪽 무대·오늘 목표·캘린더, 오른쪽 기록) |
| `03-shadowing` | 홈에서 따라 말하기 |
| `04-add-sentence` | 문장 추가 (가운데 카드) |
| `05-study-start` | 학습하기 |
| `07-sentences` | 보관함 문장 |
| `08-review` | 단어 오늘 복습 (가운데 카드) |
| `09-community` | 커뮤니티 문장 |
| `10-wallet` | 더보기 |

## 아직 없는 것: 2장

- `02-captions` (클립 자막), `06-clips` (클립함)
- 클립은 기기에만 저장되는데 아이패드 시뮬레이터에는 클립이 하나도 없어서 못 찍었다.
  클립을 넣은 뒤 두 화면을 `raw/02-captions.png`, `raw/06-clips.png`로 저장하고
  아래 명령을 다시 돌리면 된다.

## 다시 만들기

```bash
python3 store-assets/screenshots/ipad/caption_ipad.py store-assets/screenshots/ipad/raw store-assets/screenshots/ipad/captioned
```

Pillow가 있어야 한다(`pip install pillow`). 글꼴은 맥의 AppleSDGothicNeo를 쓴다.
