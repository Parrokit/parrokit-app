// '며칠 전'과 날짜 사이의 경계(정리 잡 반복 597).
//
// 일주일이 지나면 'N일 전' 대신 날짜로 적는다. 그 `>= 7`을 `> 7`로 바꿔도
// 이 함수를 부르는 테스트가 다 통과했다 - 그러면 딱 7일 된 글이 '7일 전'으로
// 나온다. 나머지 단위도 딱 1에서 넘어가는지 함께 본다.
//
// 실행: flutter test test/core/shared/time_ago_label_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/utils/calendar_date_label.dart';
import 'package:parrokit/core/shared/utils/time_ago_label.dart';

void main() {
  final now = DateTime(2026, 12, 15, 12);

  test('딱 7일이면 날짜로, 하루 모자라면 6일 전', () {
    final week = now.subtract(const Duration(days: 7));
    expect(timeAgoLabel(week, now), calendarDateLabel(week, now));
    expect(timeAgoLabel(week, now), isNot(contains('일 전')));
    expect(timeAgoLabel(now.subtract(const Duration(days: 6, hours: 23)), now),
        '6일 전');
  });

  test('딱 1일·1시간·1분에서 단위가 넘어간다', () {
    expect(timeAgoLabel(now.subtract(const Duration(days: 1)), now), '1일 전');
    expect(timeAgoLabel(now.subtract(const Duration(hours: 1)), now), '1시간 전');
    expect(timeAgoLabel(now.subtract(const Duration(minutes: 1)), now), '1분 전');
    expect(timeAgoLabel(now.subtract(const Duration(seconds: 59)), now),
        justNowLabel);
  });
}
