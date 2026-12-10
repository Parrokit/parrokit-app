import 'dart:math';

import 'package:parrokit/core/shared/utils/request_id.dart';

/// 환전 요청 id를 들고 있는 작은 그릇. 서버가 장부 키(`exchange_{id}`)로 쓴다.
///
/// 왜 필요한가(6차 반복 44): 전에는 부를 때마다 새 id를 만들었다. 그래서
/// 호출이 시간 초과로 끊겼는데 서버에서는 이미 바뀐 경우, 사용자가 다시
/// 누르면 **다른 키로 가서 두 번 환전됐다.** 서버의 멱등 장치가 아무 일도
/// 하지 않았다.
///
/// 규칙은 둘이다.
/// - **같은 환전**(금액과 방향이 같다)이면 같은 id를 다시 준다 → 서버가 거른다
/// - **다른 환전**이거나 한 번 끝난 뒤([clear])면 새 id를 준다
class ExchangeRequestId {
  ExchangeRequestId({Random? random}) : _random = random ?? Random();

  final Random _random;
  String? _id;
  int? _amount;
  bool? _parrotsToCrackers;

  /// 이번에 쓸 id. 같은 환전이면 지난 값을 그대로 준다.
  String of({required int amount, required bool parrotsToCrackers}) {
    if (_id == null ||
        _amount != amount ||
        _parrotsToCrackers != parrotsToCrackers) {
      _id = newLedgerRequestId('ex', random: _random);
      _amount = amount;
      _parrotsToCrackers = parrotsToCrackers;
    }
    return _id!;
  }

  /// 환전이 끝났다. 다음에는 새 id를 만든다.
  void clear() {
    _id = null;
    _amount = null;
    _parrotsToCrackers = null;
  }
}
