// 대시보드 앵무새 그림: 흐른 시간에 맞는 칸 고르기와 GIF 읽기(반복 751).
//
// 커버리지(반복 743)에서 `frameAt`이 한 줄도 안 돌았다. 칸마다 길이가 다른
// GIF에서 흐른 시간이 어느 칸에 드는지 고르고, 다 돌면 처음으로 감는다.
// 틀리면 앵무새가 한 칸에 멈추거나 깜빡임이 엉뚱한 때 나온다.
//
// 실행: flutter test test/features/home/parrot_frames_test.dart
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/home/dashboard/presentation/parrot_frames.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<List<ui.Image>> images(WidgetTester tester, int n) async =>
      (await tester.runAsync(() async => [
            for (var i = 0; i < n; i++)
              await createTestImage(width: 1, height: 1, cache: false),
          ]))!;

  testWidgets('칸마다 길이대로 고르고 다 돌면 처음으로 감는다', (tester) async {
    final f = await images(tester, 3);
    final parrot = ParrotFrames(f, [100, 200, 300]);
    addTearDown(parrot.dispose);

    expect(parrot.totalMs, 600);
    expect(parrot.frameAt(0), same(f[0]));
    expect(parrot.frameAt(99), same(f[0]));
    expect(parrot.frameAt(100), same(f[1]));
    expect(parrot.frameAt(299), same(f[1]));
    expect(parrot.frameAt(300), same(f[2]));
    expect(parrot.frameAt(599), same(f[2]));
    expect(parrot.frameAt(600), same(f[0]), reason: '다 돌면 처음');
    expect(parrot.frameAt(750), same(f[1]));
  });

  testWidgets('칸이 하나이거나 길이가 0이면 첫 칸', (tester) async {
    final f = await images(tester, 2);
    final single = ParrotFrames([f[0]], [100]);
    final zero = ParrotFrames(f, [0, 0]);

    expect(single.frameAt(12345), same(f[0]));
    expect(zero.frameAt(12345), same(f[0]));
    single.dispose();
    zero.frames[1].dispose();
  });

  // 실제 그림은 칸을 모두 읽는다(정리 잡 반복 913). 못 읽는 길만 보는 테스트뿐이라
  // `if (frames.isEmpty) return null`을 뒤집어도 통과했다 - 그러면 칸을 다 읽고도
  // null을 돌려 홈 무대에 앵무새가 안 그려진다.
  testWidgets('앱의 앵무새 그림은 칸을 읽어 돌려준다', (tester) async {
    final frames = await tester.runAsync(() => ParrotFrames.load());
    expect(frames, isNotNull);
    expect(frames!.frames, isNotEmpty);
    expect(frames.durationsMs, hasLength(frames.frames.length));
    for (final image in frames.frames) {
      image.dispose();
    }
  });

  testWidgets('그림을 읽지 못하면 null', (tester) async {
    final loaded = await tester
        .runAsync(() => ParrotFrames.load('assets/no/such/parrot.gif'));
    expect(loaded, isNull);
  });
}
