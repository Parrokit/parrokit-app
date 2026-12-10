// 쇼츠 한 장은 보일 때만 영상을 불러온다(반복 712).
//
// 아무 테스트도 `ShortsPage`를 띄우지 않아, 보일 때 불러오기·안 보이면 놓기·
// 광고에서 돌아오면 다시 불러오기를 바꿔도(`==`↔`!=`) 통과했다.
//
// 테스트에선 파일이 없으니 불러오기는 늘 보관함에 클립을 묻고(`fetchClipById`)
// 못 찾아 실패한다. 묻는 횟수가 곧 불러오기를 시도한 횟수다.
//
// 실행: flutter test test/features/collection/shorts_page_activation_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/state/provider/clip_provider.dart';
import 'package:parrokit/data/models/clip_view.dart';
import 'package:parrokit/features/collection/clip/shorts/presentation/widgets/shorts_page.dart';
import 'package:provider/provider.dart';

class _Clips extends ChangeNotifier implements ClipProvider {
  int asks = 0;

  @override
  Future<ClipView?> fetchClipById(int clipId) async {
    asks++;
    return null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _failed = '영상을 다시 불러오지 못했어요.';

void main() {
  late _Clips clips;
  late ValueNotifier<bool> active;
  late ValueNotifier<bool> paused;

  setUp(() {
    clips = _Clips();
    active = ValueNotifier(false);
    paused = ValueNotifier(false);
  });

  // 파일 있는지 보기는 진짜 입출력이라 가짜 시계 안에선 끝나지 않는다.
  Future<void> settle(WidgetTester tester) async {
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump();
  }

  Future<void> pumpPage(WidgetTester tester) async {
    await tester.pumpWidget(ChangeNotifierProvider<ClipProvider>.value(
      value: clips,
      child: MaterialApp(
        home: Scaffold(
          body: ValueListenableBuilder<bool>(
            valueListenable: active,
            builder: (_, isActive, __) => ShortsPage(
              clipId: 7,
              filePath: '/no/such/clip.mp4',
              durationMs: 1000,
              segments: const [],
              onEnded: () {},
              autoNextEnabled: false,
              isActive: isActive,
              pauseSignal: paused,
              showSubtilte: true,
            ),
          ),
        ),
      ),
    ));
    await settle(tester);
  }

  testWidgets('안 보이는 장은 불러오지 않고, 보이게 되면 그때 불러온다', (tester) async {
    await pumpPage(tester);
    expect(clips.asks, 0);
    expect(find.text(_failed), findsNothing);

    active.value = true;
    await tester.pump();
    await settle(tester);

    expect(clips.asks, 1);
    expect(find.text(_failed), findsOneWidget);
  });

  testWidgets('광고로 멈췄다 돌아오면 보이는 장은 다시 불러온다', (tester) async {
    active.value = true;
    await pumpPage(tester);
    expect(clips.asks, 1);

    paused.value = true;
    await settle(tester);
    paused.value = false;
    await settle(tester);

    expect(clips.asks, 2);
  });
}
