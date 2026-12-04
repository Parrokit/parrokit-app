// 플레이어 막대를 눌러·끌어 옮기기와 속도 고르기(정리 잡 반복 521).
//
// 막대의 시계는 `segment_timeline_clock_test`가 본다. 남은 것:
// - 막대를 누르거나 끌면 누른 자리의 비율만큼 영상 전체 길이에서 옮긴다
//   (구간이 아니라 전체 - 다른 구간으로 건너뛸 수 있게)
// - 막대 밖으로 끌어도 처음·끝을 넘지 않는다
// - 속도 단추는 0.75~2배 다섯 가지를 보여 주고 고른 것을 알린다
//
// 실행: flutter test test/features/player/timeline_seek_speed_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/utils/speed_label.dart';
import 'package:parrokit/features/collection/clip/player/presentation/engine/clip_player_engine.dart';
import 'package:parrokit/features/collection/clip/player/presentation/widgets/segment_timeline.dart';
import 'package:parrokit/features/collection/clip/player/presentation/widgets/seek_gesture_layer.dart';
import 'package:parrokit/features/collection/clip/player/presentation/widgets/speed_menu.dart';

class _Engine extends ChangeNotifier implements ClipPlayerEngine {
  @override
  Future<void> dispose() async => super.dispose();

  @override
  Duration get position => const Duration(seconds: 2);
  @override
  Duration get duration => const Duration(seconds: 80);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('막대 옮기기', () {
    late List<Duration> seeks;

    Future<Rect> pump(WidgetTester tester) async {
      seeks = [];
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 400,
              child: SegmentTimeline(
                engine: _Engine(),
                // 구간은 10~20초. 막대는 그래도 영상 전체(80초)를 잰다.
                start: const Duration(seconds: 10),
                end: const Duration(seconds: 20),
                onSeek: seeks.add,
              ),
            ),
          ),
        ),
      ));
      return tester.getRect(find.byType(SeekGestureLayer));
    }

    testWidgets('누른 자리의 비율만큼 영상 전체에서 옮긴다', (tester) async {
      final bar = await pump(tester);
      await tester.tapAt(Offset(bar.left + bar.width / 4, bar.center.dy));
      await tester.tapAt(Offset(bar.left + bar.width * 3 / 4, bar.center.dy));
      expect(seeks.map((d) => d.inMilliseconds), [20000, 60000]);
      // 밀리초 끝수는 반올림한다(내리면 누른 자리보다 앞으로 간다).
      seeks.clear();
      await tester.tapAt(Offset(bar.left + 2, bar.center.dy));
      final exact = 2 / bar.width * 80000;
      expect(exact - exact.floor(), greaterThan(0.5), reason: '끝수가 .5를 넘는 자리');
      expect(seeks.single.inMilliseconds, exact.round());
    });

    testWidgets('끌면 따라 옮기고, 막대 밖으로 끌어도 처음·끝을 넘지 않는다', (tester) async {
      final bar = await pump(tester);
      final gesture =
          await tester.startGesture(Offset(bar.center.dx, bar.center.dy));
      // 처음 움직임은 끌기로 알아보는 데 쓰인다. 그다음부터 자리마다 옮긴다.
      await gesture.moveBy(const Offset(40, 0));
      await gesture.moveBy(const Offset(40, 0)); // 가운데 + 80
      await gesture.moveBy(const Offset(2000, 0));
      await gesture.moveBy(const Offset(-5000, 0));
      await gesture.up();
      await tester.pump();
      final expected = ((bar.width / 2 + 80) / bar.width * 80000).round();
      expect(seeks.map((d) => d.inMilliseconds), contains(expected));
      expect(seeks.map((d) => d.inMilliseconds), contains(80000),
          reason: '끝을 넘지 않는다');
      expect(seeks.last, Duration.zero, reason: '처음을 넘지 않는다');
      expect(
          seeks.every((d) => d >= Duration.zero && d.inSeconds <= 80), isTrue);
    });
  });

  group('속도 단추', () {
    testWidgets('지금 속도를 적고, 다섯 가지 중 고른 것을 알린다', (tester) async {
      final picked = <double>[];
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: Center(child: SpeedMenu(value: 1.25, onSelected: picked.add)),
        ),
      ));
      expect(find.text(speedLabel(1.25)), findsOneWidget);

      await tester.tap(find.byType(SpeedMenu));
      await tester.pumpAndSettle();
      for (final s in [0.75, 1.0, 1.5, 2.0]) {
        expect(find.text(speedLabel(s)), findsOneWidget, reason: '$s');
      }
      expect(find.text(speedLabel(1.25)), findsNWidgets(2), reason: '단추 + 목록');

      await tester.tap(find.text(speedLabel(1.5)));
      await tester.pumpAndSettle();
      expect(picked, [1.5]);
    });
  });
}
