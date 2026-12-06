// 커뮤니티 마감 안내의 경계(정리 잡 반복 605).
//
// 하루 넘게 남으면 달력 날짜로 'N일 뒤', 그 안이면 시간·분으로 센다. 그
// `inHours >= 24`를 `> 24`로 바꿔도 이 함수를 부르는 테스트가 다 통과했다 -
// 그러면 딱 하루 남은 투표가 '24시간 뒤 마감'으로 보인다.
//
// 실행: flutter test test/features/community/community_deadline_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/community/shell/domain/community_deadline.dart';

void main() {
  final now = DateTime(2026, 12, 15, 12);

  test('딱 24시간 남으면 1일 뒤', () {
    expect(communityDeadlineLabel(now.add(const Duration(hours: 24)), now),
        '1일 뒤 마감');
  });

  test('하루에서 1분 모자라면 시간·분으로', () {
    expect(
        communityDeadlineLabel(
            now.add(const Duration(hours: 23, minutes: 59)), now),
        '23시간 59분 뒤 마감');
  });

  test('딱 1시간·딱 1분·0분에서 넘어간다', () {
    expect(communityDeadlineLabel(now.add(const Duration(hours: 1)), now),
        '1시간 뒤 마감');
    expect(communityDeadlineLabel(now.add(const Duration(minutes: 1)), now),
        '1분 뒤 마감');
    expect(communityDeadlineLabel(now, now), '곧 마감');
  });
}
