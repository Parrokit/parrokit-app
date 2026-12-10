// 쇼츠가 지금 위치에 맞는 자막 줄을 고르는 곳(정리 잡 반복 615).
//
// `segmentForPosition`을 직접 보는 테스트가 없었다. 구간은 시작 시각을 품고
// 끝 시각은 품지 않는다(`pos >= start && pos < end`). `>=`를 `>`로 바꿔도 다
// 통과했다 - 그러면 구간이 시작하는 바로 그 순간에 자막이 비고, 이어 붙은
// 구간 사이에서 한 박자 깜빡인다.
//
// 실행: flutter test test/features/collection/shorts_segment_position_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/data/local/app_database.dart';
import 'package:parrokit/features/collection/clip/shorts/presentation/widgets/shorts_page.dart';

Segment _seg(int id, int start, int end) => Segment(
    id: id,
    clipId: 1,
    startMs: start,
    endMs: end,
    original: '$id',
    pron: '',
    trans: '');

void main() {
  final segs = [_seg(1, 1000, 2000), _seg(2, 2000, 3000)];
  int? at(int ms) => segmentForPosition(segs, Duration(milliseconds: ms))?.id;

  test('딱 시작 시각이면 그 구간', () {
    expect(at(1000), 1);
  });

  test('딱 끝 시각이면 이어 붙은 다음 구간, 마지막 끝이면 없음', () {
    expect(at(2000), 2);
    expect(at(1999), 1);
    expect(at(3000), isNull);
  });

  test('첫 구간 앞이면 없음', () {
    expect(at(999), isNull);
  });
}
