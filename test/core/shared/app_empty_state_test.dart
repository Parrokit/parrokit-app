// 빈 화면의 단추는 글과 동작을 함께 줄 때만 나온다(정리 잡 반복 646).
//
// `actionLabel != null && onAction != null`을 `||`로 바꿔도 테스트가 다
// 통과했다. 부르는 쪽이 늘 둘 다 주거나 둘 다 안 줘서다. 그러면 글만 주면
// 눌러도 안 되는 단추가 나오고, 동작만 주면 `actionLabel!`에서 넘어진다.
//
// 실행: flutter test test/core/shared/app_empty_state_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/shared/widgets/app_empty_state.dart';

void main() {
  Future<void> show(WidgetTester tester, AppEmptyState state) =>
      tester.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: state),
      ));

  testWidgets('글과 동작을 함께 주면 단추가 나오고 누르면 부른다', (tester) async {
    var taps = 0;
    await show(
        tester,
        AppEmptyState(
            title: '비었어요', actionLabel: '다시', onAction: () => taps++));
    await tester.tap(find.text('다시'));
    expect(taps, 1);
  });

  testWidgets('글만 주면 단추가 없다', (tester) async {
    await show(tester, const AppEmptyState(title: '비었어요', actionLabel: '다시'));
    expect(find.byType(FilledButton), findsNothing);
    expect(find.text('다시'), findsNothing);
  });

  testWidgets('동작만 주면 단추가 없고 넘어지지 않는다', (tester) async {
    await show(tester, AppEmptyState(title: '비었어요', onAction: () {}));
    expect(find.byType(FilledButton), findsNothing);
    expect(tester.takeException(), isNull);
  });

  // 아이콘은 준 때만 그린다(`icon != null`). `==`로 바꿔도 통과했다(정리 잡
  // 반복 698) - 그러면 준 아이콘이 사라지고 안 준 곳에 빈 자리가 생긴다.
  testWidgets('아이콘은 준 때만 그린다', (tester) async {
    await show(
        tester, const AppEmptyState(title: '비었어요', icon: Icons.inbox_rounded));
    expect(find.byIcon(Icons.inbox_rounded), findsOneWidget);

    await show(tester, const AppEmptyState(title: '비었어요'));
    expect(find.byType(Icon), findsNothing);
  });
}
