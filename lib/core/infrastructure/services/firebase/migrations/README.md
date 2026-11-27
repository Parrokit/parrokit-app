# Firebase App Migration Notes

## coins_to_parrots

- 목적: 아주 옛 문서가 패롯을 두던 Firestore `coins` 칸을 `parrots`로 읽는다.
- 위치: `lib/core/infrastructure/services/firebase/migrations/coins_to_parrots_migration.dart`
- 동작:
  - `parrots`와 `coins`가 함께 있으면 합쳐서 보여 준다.
  - `coins`만 있으면 그 값을 패롯으로 보여 준다.
  - **앱은 문서를 고치지 않는다.** 전에는 읽는 시점에 `coins`를 지우고
    `parrots`로 옮겨 썼는데, 2026-11-25 규칙부터 앱은 `parrots`·`coins`를
    쓸 수 없다(`firestore.rules`). 그 쓰기는 permission-denied로 던지기만
    했고, 그 바람에 옛 칸이 남은 문서는 읽기까지 실패해서 걷어냈다.
  - 칸을 실제로 옮기는 것은 서버다. `functions/src/wallet.ts`의 장부 쓰기가
    잔액을 고칠 때 `coins`를 지운다.
- 사용처: `FirebaseUserService`의 유저 문서 로딩 경로.
- 누가 걸리나: `coins`는 2026-05-27에 `parrots`로 이름이 바뀌었고 App Store
  첫 출시는 그 뒤다. 그래서 옛 칸이 남을 수 있는 문서는 출시 전에 만든
  계정뿐이다.
- 종료 기준: 옛 칸이 남은 문서가 없어지면 `coins` 호환 읽기와 이 문서를 제거한다.
