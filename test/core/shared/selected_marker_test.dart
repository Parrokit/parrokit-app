// 고른 칸 표시(아래 탭·학습 언어 고르기)(정리 잡 반복 689).
//
// 고른 것만 '골라짐'으로 그리는 `== `를 `!=`로 바꿔도 테스트가 통과했다. 그러면
// 아래 탭은 지금 탭만 빼고 모두 골라진 것으로 읽히고(화면 읽기도), 언어 고르기
// 시트는 지금 언어만 빼고 모두 체크가 붙는다.
//
// 실행: flutter test test/core/shared/selected_marker_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/app/navigation/app_bottom_navbar.dart';
import 'package:parrokit/core/shared/widgets/learning_language_picker.dart';

void main() {
  testWidgets('아래 탭은 지금 탭 하나만 골라진 것으로 읽힌다', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        bottomNavigationBar: AppBottomNavBar(currentIndex: 2, onTap: (_) {}),
      ),
    ));
    // 바깥 막대가 지원을 묻는 동안 첫 그림은 비어 있다. 한 번 더 그린다.
    await tester.pump();
    final selected = [
      for (final node in tester.widgetList<Semantics>(find.byType(Semantics)))
        if (node.properties.selected == true) node.properties.label,
    ];
    expect(selected, ['홈']);
  });

  testWidgets('언어 고르기 시트는 지금 언어에만 체크를 붙인다', (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: LearningLanguagePicker(value: '일본어', onChanged: (_) {}),
      ),
    ));
    await tester.tap(find.text('일본어'));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    final row = find.ancestor(
        of: find.byIcon(Icons.check_circle_rounded),
        matching: find.byType(ListTile));
    expect(
        find.descendant(of: row, matching: find.text('일본어')), findsOneWidget);
  });
}
