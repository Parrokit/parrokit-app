// 연습 알림의 경계값(정리 잡 반복 756, 경계 변이 훑기).
// - 간격 이름: 60분은 '1시간마다'다. 고를 수 있는 간격에 60이 있다.
// - 하루 한 번 알림도 기기가 들고 있을 수 있는 수(maxCount)에서 끊는다.
//   iOS는 예약 알림을 64개까지만 들고 있어서, 넘기면 뒤의 것이 말없이 버려진다.
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/practice_reminder.dart';

void main() {
  test('60분부터는 시간으로 읽는다', () {
    expect(reminderIntervalChoices, contains(60));
    expect(reminderIntervalLabel(59), '59분마다');
    expect(reminderIntervalLabel(60), '1시간마다');
    expect(reminderIntervalLabel(90), '1시간 30분마다');
  });

  test('하루 한 번 알림도 maxCount를 넘겨 예약하지 않는다', () {
    final times = reminderTimes(DateTime(2026, 11, 14, 8), 9, 0,
        days: 14, maxCount: 3, jitterMinutes: 0);
    expect(times, [
      DateTime(2026, 11, 14, 9),
      DateTime(2026, 11, 15, 9),
      DateTime(2026, 11, 16, 9),
    ]);
  });
}
