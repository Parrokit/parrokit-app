// 시각 칸(분·초·밀리초)의 좁은 자리(정리 잡 반복 781, 부정 빼기).
// 넓은 자리는 칸 위에 이름('시작'·'끝')을 적고, 좁은 자리(구간 미세 조정 등)는
// 이름 줄을 빼서 높이를 아낀다. 이 갈래가 뒤집히면 좁은 자리에 이름이 붙고
// 넓은 자리에서 빠진다. 좁은 자리를 띄우는 테스트가 없었다.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/content-studio/captioning/presentation/widgets/time_triplet_field.dart';

void main() {
  Future<void> pump(WidgetTester tester, {required bool compact}) =>
      tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: TimeTripletField(
            label: '끝 시각',
            target: TextEditingController(text: '00:01.500'),
            showGuide: false,
            compact: compact,
          ),
        ),
      ));

  testWidgets('넓은 자리는 칸 위에 이름을 적는다', (tester) async {
    await pump(tester, compact: false);
    expect(find.text('끝 시각'), findsOneWidget);
  });

  testWidgets('좁은 자리는 이름 줄을 뺀다', (tester) async {
    await pump(tester, compact: true);
    expect(find.text('끝 시각'), findsNothing);
    expect(find.byType(TextField), findsNWidgets(3), reason: '칸 셋은 그대로');
  });
}
