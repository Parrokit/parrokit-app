// 결제를 여는 화면이 스스로 패롯을 넣지 않는지 본다(5차 568).
//
// 앱이 직접 넣던 때는 영수증을 확인하는 곳이 없어서, 결제를 거치지 않고
// 자기 문서의 parrots를 올려도 그대로 패롯이 됐다. 패롯은 Whisper·Gemini·
// R2를 쓰는 값이라 그만큼 서버 비용이 나간다. 지금은 RevenueCat 웹훅을 받은
// 서버가 넣는다.
//
// 전에는 이 검사가 옛 결제 화면 두 개(payment_section, coin_store_section)만
// 봤다. 그 화면들은 앱이 쓰지 않아 지웠고, 검사는 지금 결제를 여는 파일을
// 보게 옮겼다. 파일 이름을 손으로 적어 두면 또 낡으므로, 결제를 여는 호출이
// 있는 파일을 찾아서 본다.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _storePaywall =
    'lib/features/settings/more/presentation/sections/store_paywall.dart';

String _code(String path) => File(path)
    .readAsLinesSync()
    .where((line) => !line.trimLeft().startsWith('//'))
    .join('\n');

/// 결제 화면을 띄우거나 결제를 거는 호출.
final _opensPurchase = RegExp(r'RevenueCatUI\.present|Purchases\.purchase');

List<String> _purchaseFiles() => Directory('lib')
    .listSync(recursive: true)
    .whereType<File>()
    .map((file) => file.path)
    .where((path) => path.endsWith('.dart'))
    .where((path) => _opensPurchase.hasMatch(_code(path)))
    .toList()
  ..sort();

void main() {
  test('결제를 여는 파일을 찾는다', () {
    // 하나도 못 찾으면 아래 검사가 아무것도 보지 않고 통과한다.
    expect(_purchaseFiles(), contains(_storePaywall));
  });

  test('결제를 여는 파일이 스스로 패롯을 넣지 않는다', () {
    for (final path in _purchaseFiles()) {
      final code = _code(path);
      expect(code.contains('addCoins('), isFalse, reason: path);
      expect(code.contains('addParrots('), isFalse, reason: path);
    }
  });
}
