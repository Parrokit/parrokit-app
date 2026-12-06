// 쇼츠 진행 표시줄 계산의 양 끝(정리 잡 반복 614).
//
// 둘 다 `>=`·`<=`를 `>`·`<`로 바꿔도 다 통과했는데, 바꾸면 터지는 자리다.
// - 한 묶음 크기가 0이면 칸을 안 그린다. `< 0`이면 아래에서 `% 0`으로 나눠 터진다
// - 지금 자리가 딱 목록 길이면 마지막 클립으로 맞춘다. `>`면 목록 밖을 읽는다
// (기존 `shorts_progress_test`는 `dart format` 밖이라 새 파일에 쓴다.)
//
// 실행: flutter test test/features/collection/shorts_progress_edges_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/collection/clip/shorts/presentation/shorts_progress.dart';

void main() {
  const feed = [11, 12, 13];

  test('묶음 크기가 0이면 아무 칸도 그리지 않는다(터지지 않는다)', () {
    final bar = shortsProgress(currentIndex: 1, clipIds: feed, pageSize: 0);
    expect([bar.index, bar.total], [0, 0]);
  });

  test('자리가 딱 목록 길이면 마지막 클립 칸을 밝힌다', () {
    final bar = shortsProgress(currentIndex: 3, clipIds: feed, pageSize: 10);
    expect([bar.index, bar.total], [2, 3]);
  });
}
