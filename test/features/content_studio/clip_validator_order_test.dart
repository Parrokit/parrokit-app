// 구간 겹침 검사는 시작 시각 차례로 줄 세운 뒤 본다(정리 잡 반복 564).
//
// 그 줄 세우기를 빼도 클립 검사를 부르는 테스트 열 파일이 다 통과했다. 모든
// 테스트가 구간을 이미 시간 차례로 줬기 때문이다. 빼면 차례가 뒤섞인 구간이
// 겹치지 않아도 '겹치는 구간이 있어요'로 저장이 막히고, 거꾸로 앞뒤로
// 떨어진 두 구간 사이에 낀 겹침을 놓칠 수 있다.
//
// 실행: flutter test test/features/content_studio/clip_validator_order_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/content-studio/captioning/domain/models/clip_form_data.dart';
import 'package:parrokit/features/content-studio/captioning/domain/validators/clip_validator.dart';

SegmentInput _seg(String start, String end) =>
    SegmentInput(start: start, end: end, original: 'Hi', pron: '하이', ko: '안녕');

void main() {
  final validator = ClipValidator();
  String? message(List<SegmentInput> segments) =>
      validator.validateSegments(segments, 10000).errorMessage;

  test('차례가 뒤섞여도 겹치지 않으면 통과한다', () {
    expect(
        message([
          _seg('00:05.000', '00:06.000'),
          _seg('00:01.000', '00:02.000'),
          _seg('00:03.000', '00:04.000'),
        ]),
        isNull);
  });

  test('차례가 뒤섞여도 겹치면 잡는다', () {
    // 첫째와 셋째가 겹친다(1~3초, 2~2.5초). 둘째는 멀리 떨어져 있다.
    // 화면 번호로 알린다(2026-12-07, 사용자 승인으로 고침). 전에는 시작
    // 차례로 줄 세운 뒤의 자리라 '1번, 2번'이라고 엉뚱한 둘째를 짚었다.
    expect(
        message([
          _seg('00:01.000', '00:03.000'),
          _seg('00:08.000', '00:09.000'),
          _seg('00:02.000', '00:02.500'),
        ]),
        '겹치는 구간이 있어요: 1번, 3번');
  });

  // 긴 구간 하나가 짧은 둘을 품을 때. 겹침이 '있는지'는 끝 시각으로 줄
  // 세워도 같게 나오지만, 알려 주는 둘은 시작 차례로 처음 만나는 겹침이어야
  // 한다(긴 구간과 그 안의 첫 짧은 구간). 번호는 화면 번호다.
  test('긴 구간이 짧은 둘을 품으면 긴 구간과 그 안의 첫 구간을 알린다', () {
    expect(
        message([
          _seg('00:04.000', '00:05.000'),
          _seg('00:01.000', '00:10.000'),
          _seg('00:02.000', '00:03.000'),
        ]),
        '겹치는 구간이 있어요: 2번, 3번');
  });

  test('끝과 시작이 딱 맞닿은 것은 겹침이 아니다', () {
    expect(
        message([
          _seg('00:02.000', '00:03.000'),
          _seg('00:01.000', '00:02.000'),
        ]),
        isNull);
  });

  // 화면 차례가 거꾸로여도 작은 번호부터 적는다.
  test('뒤 구간이 앞 시각이어도 번호는 작은 것부터', () {
    expect(
        message([
          _seg('00:05.000', '00:07.000'),
          _seg('00:01.000', '00:06.000'),
        ]),
        '겹치는 구간이 있어요: 1번, 2번');
  });
}
