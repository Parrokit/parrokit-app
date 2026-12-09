// 크기 표시(5차 363).
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/utils/format_bytes.dart';

void main() {
  test('0 이하는 0 B', () {
    expect(formatBytes(0), '0 B');
    expect(formatBytes(-5), '0 B');
  });

  test('바이트는 소수점 없이', () {
    expect(formatBytes(980), '980 B');
  });

  test('10보다 작으면 한 자리까지', () {
    expect(formatBytes(1536), '1.5 KB');
  });

  test('10 이상이면 소수점을 뗀다', () {
    expect(formatBytes(12 * 1024 * 1024), '12 MB');
  });

  test('GB에서 멈춘다', () {
    expect(formatBytes(3 * 1024 * 1024 * 1024), '3.0 GB');
  });

  // 경계에 딱 맞을 때(정리 잡 반복 595). `>=`를 `>`로 바꿔도 다 통과했다.
  // 그러면 딱 1024바이트가 '1024 B'로, 딱 10 KB가 '10.0 KB'로 나온다.
  test('딱 1024바이트는 1 KB 단위로, 딱 10이면 소수점을 뗀다', () {
    expect(formatBytes(1023), '1023 B');
    expect(formatBytes(1024), '1.0 KB');
    expect(formatBytes(10 * 1024), '10 KB');
    expect(formatBytes(1024 * 1024), '1.0 MB');
  });

  // GB보다 큰 단위는 없다(정리 잡 반복 834, `+ 1`↔`- 1` 바꾸기). 1024 GB를 넘는
  // 크기를 넣어 보는 테스트가 없어서 `unitIndex < units.length - 1`을 `+ 1`로
  // 바꿔도 통과했다 - 그러면 단위 목록 밖을 읽어 넘어진다(RangeError).
  test('1024 GB를 넘어도 GB로 적는다', () {
    expect(formatBytes(5 * 1024 * 1024 * 1024 * 1024), '5120 GB');
  });
}
