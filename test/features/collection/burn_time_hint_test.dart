// 자막 굽기 시간 어림말의 경계(정리 잡 반복 608).
//
// 1분 영상에 30초쯤 걸린다고 보고, 어림 시간이 60초가 되면 '1분쯤'으로 넘어간다.
// 그 `seconds < 60`을 `<= 60`으로 바꿔도 다 통과했다 - 그러면 2분짜리 영상이
// '60초쯤 걸려요.'로 보인다. 10초 아래를 '10초쯤'으로 묶는 `<= 10`은 같은 뜻이다
// (딱 10초면 다음 줄도 '10초쯤').
//
// 실행: flutter test test/features/collection/burn_time_hint_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/collection/clip/export/domain/subtitle_burn.dart';

void main() {
  test('어림 시간이 딱 60초면 1분쯤, 59초면 초로', () {
    expect(burnTimeHint(const Duration(seconds: 120)), '1분쯤 걸려요.');
    expect(burnTimeHint(const Duration(seconds: 118)), '59초쯤 걸려요.');
  });

  test('딱 10초·그 아래는 10초쯤으로 묶는다', () {
    expect(burnTimeHint(const Duration(seconds: 20)), '10초쯤 걸려요.');
    expect(burnTimeHint(const Duration(seconds: 22)), '11초쯤 걸려요.');
    expect(burnTimeHint(const Duration(seconds: 21)), '11초쯤 걸려요.',
        reason: '10.5초는 반올림');
    expect(burnTimeHint(Duration.zero), '10초쯤 걸려요.');
  });
}
