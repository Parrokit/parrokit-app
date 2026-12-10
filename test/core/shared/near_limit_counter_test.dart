// 입력칸 글자 수 표시(nearLimitCounter, 5차 565). 정리 잡 반복 761.
// - 한도의 90%부터 '현재/한도'를 적는다. 그 아래면 카운터를 아예 붙이지 않는다
// - 한도에 닿으면 빨갛게 적는다(넘쳤다는 표시)
// 단어·문장·예문 칸이 모두 이 함수를 쓴다. 경계가 하나 밀리면 300자 한도에서
// 269자부터 숫자가 붙거나, 꽉 찼는데도 회색으로 남는다.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/shared/theme/components/inputs/app_input_theme.dart';

void main() {
  Future<BuildContext> contextOf(WidgetTester tester) async {
    late BuildContext captured;
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Builder(builder: (context) {
        captured = context;
        return const SizedBox();
      }),
    ));
    return captured;
  }

  Text? counter(BuildContext context, int length, int? max) =>
      nearLimitCounter(context,
          currentLength: length, maxLength: max, isFocused: true) as Text?;

  testWidgets('한도의 90%부터 숫자를 붙인다', (tester) async {
    final context = await contextOf(tester);
    expect(counter(context, 269, 300), isNull);
    expect(counter(context, 270, 300)?.data, '270/300');
    expect(counter(context, 5, null), isNull, reason: '한도가 없으면 세지 않는다');
  });

  testWidgets('한도에 닿으면 빨갛게, 그 전에는 흐리게 적는다', (tester) async {
    final context = await contextOf(tester);
    final cs = Theme.of(context).colorScheme;
    expect(counter(context, 299, 300)!.style!.color, cs.onSurfaceVariant);
    expect(counter(context, 300, 300)!.style!.color, cs.error);
  });
}
