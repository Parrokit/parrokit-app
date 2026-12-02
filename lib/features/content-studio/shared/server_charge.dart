// 서버가 패롯을 깎는 요청의 칸 이름(정리 잡 반복 176).
//
// 영상·음성·자막 만들기는 요청에 `serverCharge: true`를 실어 보낸다. 서버는
// **이 칸이 true일 때만** 깎는다 - 없으면 '옛 앱'으로 보고 0을 깎는다(옛 앱은
// 스스로 깎았다). 지금 앱은 스스로 깎지 않으므로 **이름이 틀리면 공짜로
// 만들어진다.** 깎은 양은 응답의 `chargedParrots`로 돌아온다.
//
// 세 파일이 이 이름을 손으로 적고 있었다. 서버(`contentStudioAi.ts`·
// `captioningAi.ts`)와 같은지 `server_charge_field_test`가 본다.

/// 요청 칸: 서버가 깎으라는 표시.
const String serverChargeField = 'serverCharge';

/// 응답 칸: 서버가 실제로 깎은 패롯.
const String chargedParrotsField = 'chargedParrots';
