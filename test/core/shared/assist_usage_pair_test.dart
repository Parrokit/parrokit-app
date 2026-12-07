// '그림 + 쓴 횟수 / 한도' 한 쌍(정리 잡 반복 601).
//
// 문장 추가 앱바와 단어 추가 시트 머리가 함께 쓰는데 그려 보는 테스트가
// 없었다. 다 쓰면 숫자를 경고 색으로 칠하는 `used >= total`을 `>`로 바꿔도
// 다 통과했다 - 그러면 딱 다 쓴 '3/3'이 평소 색으로 보여 아직 남은 줄 안다.
//
// 실행: flutter test test/core/shared/assist_usage_pair_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/shared/widgets/assist_icon.dart';

void main() {
  Future<Color?> colorOf(WidgetTester tester,
      {int? used, int? limit, int credits = 0, required String label}) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: AssistUsagePair(
            kind: AssistKind.meaning,
            used: used,
            limit: limit,
            credits: credits),
      ),
    ));
    return tester.widget<Text>(find.text(label)).style?.color;
  }

  ColorScheme scheme(WidgetTester tester) =>
      Theme.of(tester.element(find.byType(AssistUsagePair))).colorScheme;

  testWidgets('딱 다 쓰면 경고 색', (tester) async {
    final color = await colorOf(tester, used: 3, limit: 3, label: '3/3');
    expect(color, scheme(tester).error);
  });

  testWidgets('남았으면 평소 색', (tester) async {
    final color = await colorOf(tester, used: 2, limit: 3, label: '2/3');
    expect(color, scheme(tester).onSurfaceVariant);
  });

  testWidgets('사 둔 몫은 분모에 더하고, 그만큼 남았으면 평소 색', (tester) async {
    final color =
        await colorOf(tester, used: 3, limit: 3, credits: 1, label: '3/4');
    expect(color, scheme(tester).onSurfaceVariant);
  });

  testWidgets('아직 모르면 자리만(—), 평소 색', (tester) async {
    final color = await colorOf(tester, label: '—');
    expect(color, scheme(tester).onSurfaceVariant);
  });

  // 한도가 0이면(오늘 쓸 몫이 처음부터 없음) '0/0'을 다 쓴 것으로 칠하지 않는다.
  testWidgets('한도가 0이면 다 쓴 것으로 보지 않는다', (tester) async {
    final color = await colorOf(tester, used: 0, limit: 0, label: '0/0');
    expect(color, scheme(tester).onSurfaceVariant);
  });

  // 쓴 횟수와 한도 중 하나만 알 때도 자리만 둔다. 위 테스트는 둘 다 모르는
  // 때만 봐서 `used == null || total == null`을 `&&`로 바꿔도 통과했다(정리
  // 잡 반복 645) - 그러면 'null/3'이 보인다.
  testWidgets('하나만 알아도 자리만(—)', (tester) async {
    await colorOf(tester, limit: 3, label: '—');
    await colorOf(tester, used: 2, label: '—');
  });
}
