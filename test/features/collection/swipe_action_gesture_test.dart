// 밀어서 여는 줄의 손짓(정리 잡 반복 540).
//
// 칸 너비는 `swipe_action_width_test`가 본다. 남은 것은 손짓:
// - 왼쪽으로 빠르게 밀면 열리고, 오른쪽으로 빠르게 밀면 닫힌다
// - 천천히 밀면 절반을 넘겼을 때만 열린다(손을 떼면 가까운 쪽으로 붙는다)
// - 열린 줄을 누르면 닫힌다(동작이 아니라 닫기만)
// - 열리고 닫힐 때마다 밖에 알린다(목록이 다른 열린 줄을 닫는 데 쓴다)
//
// 실행: flutter test test/features/collection/swipe_action_gesture_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/collection/library/presentation/widgets/swipe_action_tile.dart';

void main() {
  late List<bool> changes;
  late GlobalKey<SwipeActionTileState> key;

  Future<void> pump(WidgetTester tester) async {
    changes = [];
    key = GlobalKey<SwipeActionTileState>();
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 400,
            child: SwipeActionTile(
              key: key,
              actionWidth: 160,
              onOpenChanged: changes.add,
              actions: const [Expanded(child: Text('지우기'))],
              child: const SizedBox(
                  height: 64, width: double.infinity, child: Text('줄')),
            ),
          ),
        ),
      ),
    ));
  }

  bool isOpen() => key.currentState!.isOpen;

  /// 줄 가운데. 열리면 본문이 160 밀려도 이 자리는 본문 위다.
  Finder tile() => find.byType(SwipeActionTile);

  testWidgets('왼쪽으로 빠르게 밀면 열리고, 오른쪽으로 빠르게 밀면 닫힌다', (tester) async {
    await pump(tester);
    await tester.fling(tile(), const Offset(-60, 0), 1000);
    await tester.pumpAndSettle();
    expect(isOpen(), isTrue);

    await tester.fling(tile(), const Offset(60, 0), 1000);
    await tester.pumpAndSettle();
    expect(isOpen(), isFalse);
    expect(changes, [true, false]);
  });

  testWidgets('천천히 밀면 절반을 넘겼을 때만 열린다', (tester) async {
    await pump(tester);
    await tester.timedDrag(
        tile(), const Offset(-75, 0), const Duration(seconds: 1));
    await tester.pumpAndSettle();
    // 손가락 흔들림 문턱(약 18)이 첫 움직임을 먹어 57만 밀린다(0.36).
    expect(isOpen(), isFalse, reason: '160의 절반(80)을 못 넘겼다');

    await tester.timedDrag(
        tile(), const Offset(-120, 0), const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(isOpen(), isTrue);
  });

  testWidgets('열린 줄을 누르면 닫히고, 닫힌 줄을 누르면 그대로', (tester) async {
    await pump(tester);
    await tester.tap(tile());
    await tester.pumpAndSettle();
    expect(isOpen(), isFalse);
    expect(changes, isEmpty, reason: '닫힌 줄을 누르면 아무 일도 없다');

    await tester.fling(tile(), const Offset(-60, 0), 1000);
    await tester.pumpAndSettle();
    await tester.tap(tile());
    await tester.pumpAndSettle();
    expect(isOpen(), isFalse);
    expect(changes, [true, false]);
  });

  testWidgets('밖에서 닫을 수 있다', (tester) async {
    await pump(tester);
    await tester.fling(tile(), const Offset(-60, 0), 1000);
    await tester.pumpAndSettle();
    key.currentState!.close();
    await tester.pumpAndSettle();
    expect(isOpen(), isFalse);
    expect(changes, [true, false]);
  });

  // 딱 절반에서 손을 떼면 연다(정리 잡 반복 617). `>= 0.5`를 `> 0.5`로
  // 바꿔도 다 통과했다 - 위 테스트는 57과 102만 밀었다. 첫 움직임은 손가락
  // 흔들림 문턱이 다 먹으므로(-30을 밀어도 0) 그 뒤로 정확히 민다. 잠깐 멈춰
  // 빠르기를 0으로 만든 뒤 뗀다.
  Future<double> releaseAfter(WidgetTester tester, double distance) async {
    double shift() => tester
        .widget<Transform>(
            find.descendant(of: tile(), matching: find.byType(Transform)).first)
        .transform
        .getTranslation()
        .x;
    final gesture = await tester.startGesture(tester.getCenter(tile()));
    await gesture.moveBy(const Offset(-30, 0));
    await tester.pump();
    await gesture.moveBy(Offset(-distance, 0));
    await tester.pump();
    final at = shift();
    await tester.pump(const Duration(milliseconds: 500));
    await gesture.up();
    await tester.pumpAndSettle();
    return at;
  }

  testWidgets('딱 절반(80)에서 떼면 열리고, 그보다 1 모자라면 닫힌다', (tester) async {
    await pump(tester);
    expect(await releaseAfter(tester, 80), -80);
    expect(isOpen(), isTrue);

    await pump(tester);
    expect(await releaseAfter(tester, 79), -79);
    expect(isOpen(), isFalse);
  });
}
