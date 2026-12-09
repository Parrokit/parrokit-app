// 칸이 없는 옛 기록을 읽을 때의 기본값(정리 잡 반복 785, 참·거짓 뒤집기).
// - 문장 활동: 루틴 칸(`routineEnabled`)이 없으면 **켜짐**. 루틴을 끄는 칸이
//   생기기 전 문장은 모두 앵무새가 말해 주던 문장이다. 거꾸로 보면 앱을
//   올리는 순간 옛 문장이 모두 앵무새 루틴에서 빠진다
// - 따라 말하기 시도: 성공 칸이 없으면 **실패**. 거꾸로 보면 옛 시도가 모두
//   성공으로 세어져 성공률이 부풀려진다
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/practice_log.dart';
import 'package:parrokit/core/content/sentence_activity_store.dart';

void main() {
  test('루틴 칸이 없는 옛 문장 기록은 루틴이 켜진 것으로 읽는다', () {
    final old = SentenceActivity.fromJson({'practiceCount': 2});
    expect(old.routineEnabled, isTrue);
    expect(old.liked, isFalse);
    expect(old.practiceCount, 2);

    final off = SentenceActivity.fromJson({'routineEnabled': false});
    expect(off.routineEnabled, isFalse, reason: '적어 둔 값은 그대로 읽는다');
  });

  test('성공 칸이 없는 옛 시도는 실패로 읽는다', () {
    final old = PracticeAttempt.fromJson({'at': 1000, 'sentenceId': 's1'})!;
    expect(old.success, isFalse);
    expect(old.manual, isFalse);

    final ok = PracticeAttempt.fromJson(
        {'at': 1000, 'sentenceId': 's1', 'success': true})!;
    expect(ok.success, isTrue);
  });

  // 횟수·점수 칸이 없으면 0이다(정리 잡 반복 839, `?? 0` 기본값 뒤집기). 칸이 빠진
  // 기록을 읽어 수를 보는 테스트가 없어서 `?? 0`을 `?? 1`로 바꿔도 통과했다 -
  // 그러면 한 번도 안 들은 옛 문장이 '듣기 1회·연습 1회'로 보이고, 오늘 몫도
  // 1점 쓴 것으로 센다.
  test('횟수·점수 칸이 없는 옛 문장 기록은 모두 0으로 읽는다', () {
    final old = SentenceActivity.fromJson({'routineEnabled': true});
    expect([
      old.parrotSpeakCount,
      old.practiceCount,
      old.listenCount,
      old.dayPoints,
      old.listenDayPoints,
    ], everyElement(0));
    expect(old.practicePoints, isNull, reason: '점수 칸은 없으면 없는 채로 둔다');
    expect(old.listenPoints, isNull);
  });

  test('걸린 시간 칸이 없는 옛 시도는 0으로 읽는다', () {
    final old = PracticeAttempt.fromJson({'at': 1000, 'sentenceId': 's1'})!;
    expect(old.durationMs, 0);
    expect(old.heard, '');
  });
}
