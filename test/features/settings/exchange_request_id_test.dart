import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/settings/more/domain/exchange_request_id.dart';

void main() {
  group('환전 요청 id', () {
    test('같은 환전을 다시 누르면 같은 id를 준다', () {
      final ids = ExchangeRequestId();
      final first = ids.of(amount: 1000, parrotsToCrackers: false);
      final again = ids.of(amount: 1000, parrotsToCrackers: false);
      expect(again, first);
    });

    test('금액이 다르면 새 id를 준다', () {
      final ids = ExchangeRequestId();
      final first = ids.of(amount: 1000, parrotsToCrackers: false);
      final other = ids.of(amount: 2000, parrotsToCrackers: false);
      expect(other, isNot(first));
    });

    test('방향이 다르면 새 id를 준다', () {
      final ids = ExchangeRequestId();
      final first = ids.of(amount: 1000, parrotsToCrackers: false);
      final other = ids.of(amount: 1000, parrotsToCrackers: true);
      expect(other, isNot(first));
    });

    test('한 번 끝나면 다음에는 새 id를 준다', () {
      final ids = ExchangeRequestId();
      final first = ids.of(amount: 1000, parrotsToCrackers: false);
      ids.clear();
      final next = ids.of(amount: 1000, parrotsToCrackers: false);
      expect(next, isNot(first));
    });

    test('서버 장부 키에 쓸 수 있는 모양이다', () {
      final id = ExchangeRequestId().of(amount: 1000, parrotsToCrackers: true);
      // 서버 requestIdOf가 받는 꼴: [A-Za-z0-9_-]{8,64}
      expect(RegExp(r'^[A-Za-z0-9_-]{8,64}$').hasMatch(id), isTrue);
    });
  });
}
