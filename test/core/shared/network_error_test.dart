// 예외를 '인터넷이 끊겼다'·'서버가 막았다'로 가르는 공통 판단(정리 잡 반복 580).
//
// 두 함수를 이름으로 직접 보는 테스트가 없었다. 대소문자를 맞추는
// `.toLowerCase()`를 빼도 이 파일을 부르는 테스트가 다 통과했다 - 그러면
// `SocketException: ...`, gRPC의 `UNAVAILABLE`·`PERMISSION_DENIED`처럼 대문자로
// 오는 글을 놓쳐서, 인터넷이 끊겼는데 '잠시 뒤 다시 해 주세요'만 뜬다.
//
// 실행: flutter test test/core/shared/network_error_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/utils/network_error.dart';

void main() {
  group('looksOffline', () {
    test('대문자로 오는 글도 알아본다', () {
      expect(looksOffline(const SocketException('Failed host lookup')), isTrue);
      expect(looksOffline(Exception('[cloud_firestore/UNAVAILABLE] down')),
          isTrue);
      expect(looksOffline(Exception('Client is OFFLINE')), isTrue);
      expect(looksOffline(Exception('Network is unreachable')), isTrue);
    });

    test('다른 오류는 끊긴 것이 아니다', () {
      expect(looksOffline(Exception('[cloud_firestore/permission-denied]')),
          isFalse);
      expect(looksOffline(StateError('bad state')), isFalse);
    });
  });

  group('looksPermissionDenied', () {
    test('대문자로 오는 글도 알아본다', () {
      expect(looksPermissionDenied(Exception('PERMISSION-DENIED by rules')),
          isTrue);
      expect(looksPermissionDenied(Exception('Permission denied')), isTrue);
      expect(looksPermissionDenied(Exception('UNAUTHENTICATED')), isTrue);
    });

    test('다른 오류는 막힌 것이 아니다', () {
      expect(looksPermissionDenied(Exception('[cloud_firestore/unavailable]')),
          isFalse);
    });
  });
}
