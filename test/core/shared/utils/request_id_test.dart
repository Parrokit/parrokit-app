// 서버 장부 키에 쓰는 요청 id의 꼴을 묶어 둔다.
//
// 서버(functions/src/wallet.ts의 requestIdOf)는 [A-Za-z0-9_-]{8,64}만 받고,
// 그 꼴이 아니면 말없이 다른 id를 만들어 쓴다. 그러면 같은 id를 다시 보내도
// 두 번 깎이거나 두 번 받는다. 꼴이 틀어지면 여기서 먼저 걸리게 한다.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/example_credits.dart';
import 'package:parrokit/core/content/reward_service.dart';
import 'package:parrokit/core/shared/utils/request_id.dart';
import 'package:parrokit/features/settings/more/domain/exchange_request_id.dart';

/// 정해 둔 수만 내는 난수. 시각이 같아도 결과를 알 수 있게 한다.
class _FixedRandom implements Random {
  _FixedRandom(this._value);

  final int _value;

  @override
  int nextInt(int max) => _value;

  @override
  bool nextBool() => false;

  @override
  double nextDouble() => 0;
}

final _serverAccepts = RegExp(r'^[A-Za-z0-9_-]{8,64}$');

void main() {
  group('newLedgerRequestId', () {
    test('난수가 가장 작을 때도 가장 클 때도 서버가 받는 꼴이다', () {
      for (final prefix in ['rw', 'ec', 'ex', 'tts', 'cap']) {
        final shortest = newLedgerRequestId(prefix, random: _FixedRandom(0));
        final longest =
            newLedgerRequestId(prefix, random: _FixedRandom((1 << 20) - 1));
        expect(_serverAccepts.hasMatch(shortest), isTrue, reason: shortest);
        expect(_serverAccepts.hasMatch(longest), isTrue, reason: longest);
      }
    });

    test('앞머리, 지금 시각(µs), 난수 순서로 붙는다', () {
      final before = DateTime.now().microsecondsSinceEpoch;
      final id = newLedgerRequestId('rw', random: _FixedRandom(7));
      final after = DateTime.now().microsecondsSinceEpoch;

      expect(id.startsWith('rw'), isTrue);
      expect(id.endsWith('7'), isTrue);
      final micros = int.parse(id.substring(2, id.length - 1));
      expect(micros, inInclusiveRange(before, after));
    });

    test('난수를 안 넘겨도 만들어진다', () {
      expect(_serverAccepts.hasMatch(newLedgerRequestId('rw')), isTrue);
    });
  });

  group('요청 id를 만드는 세 곳', () {
    test('연습·레벨 보상은 rw로 시작하고 서버가 받는 꼴이다', () {
      final id = newRewardRequestId();
      expect(id.startsWith('rw'), isTrue);
      expect(_serverAccepts.hasMatch(id), isTrue, reason: id);
    });

    test('몫 사기는 ec로 시작하고 서버가 받는 꼴이다', () {
      final id = ExampleCreditsService.newRequestId();
      expect(id.startsWith('ec'), isTrue);
      expect(_serverAccepts.hasMatch(id), isTrue, reason: id);
    });

    test('환전은 ex로 시작하고 넘겨받은 난수를 쓴다', () {
      final id = ExchangeRequestId(random: _FixedRandom(42))
          .of(amount: 1000, parrotsToCrackers: true);
      expect(id.startsWith('ex'), isTrue);
      expect(id.endsWith('42'), isTrue);
      expect(_serverAccepts.hasMatch(id), isTrue, reason: id);
    });
  });
}
