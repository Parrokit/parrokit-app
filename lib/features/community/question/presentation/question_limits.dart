// 질문을 올릴 때 서버가 받아 주는 범위(6차 반복 83).
//
// 서버(functions/src/questionInput.ts)가 보상을 `MIN_REWARD..MAX_REWARD`,
// `% REWARD_STEP === 0`으로 검사하고 마감을 `MAX_DEADLINE_MS` 안으로
// 검사한다. 앱이 그 범위를 벗어난 값을 보내면 **다 적어 놓고 올리기를 누른
// 뒤에** invalid-argument로 거절된다.
//
// 전에는 화면이 `min: 100, max: 5000, divisions: 49`를 **손으로** 적었다.
// 49는 (5000-100)/100을 사람이 계산한 값이다. 최대를 3000으로 바꾸고 49를
// 그대로 두면 눈금이 59.18씩 움직여 159·218 같은 값이 나오고, 서버의
// `% 100` 검사에 걸려 **질문이 안 올라간다.** 그래서 눈금을 식에서 뽑는다.

/// 보상 크래커의 최솟값. 서버 MIN_REWARD와 같아야 한다.
const int questionMinReward = 100;

/// 보상 크래커의 최댓값. 서버 MAX_REWARD와 같아야 한다.
const int questionMaxReward = 5000;

/// 보상 크래커가 움직이는 단위. 서버 REWARD_STEP과 같아야 한다.
const int questionRewardStep = 100;

/// 보상 슬라이더의 눈금 수. **손으로 적지 않는다.**
int get questionRewardDivisions =>
    (questionMaxReward - questionMinReward) ~/ questionRewardStep;

/// 마감까지 고를 수 있는 최대 날수.
///
/// 서버는 15일까지 받아 주지만(MAX_DEADLINE_MS) 앱은 14일까지만 고르게 한다.
/// **앱이 더 좁은 것은 괜찮다** - 거절되지 않는다. 넓어지면 거절된다.
const int questionMaxDeadlineDays = 14;

/// 마감 슬라이더의 최솟값(오늘은 고를 수 없다).
const int questionMinDeadlineDays = 1;

/// 마감 슬라이더의 눈금 수.
int get questionDeadlineDivisions =>
    questionMaxDeadlineDays - questionMinDeadlineDays;
