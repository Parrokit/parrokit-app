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
}
