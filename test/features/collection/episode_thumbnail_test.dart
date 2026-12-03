// 보관함 클립 줄의 작은 썸네일(정리 잡 반복 432).
//
// 썸네일이 있으면 그림 위에 어둡게 덮고 재생 표시를, 없으면 빈 칸에 재생
// 표시를 둔다. 아래에 길이를 적는다. 테스트 파일이 없었다.
//
// 실행: flutter test test/features/collection/episode_thumbnail_test.dart
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/collection/library/presentation/widgets/episode_thumbnail.dart';

/// 가로세로 1점짜리 투명 PNG.
final _png = Uint8List.fromList(const [
  0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, //
  0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01,
  0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00,
  0x0A, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0x00, 0x01, 0x00, 0x00,
  0x05, 0x00, 0x01, 0x0D, 0x0A, 0x2D, 0xB4, 0x00, 0x00, 0x00, 0x00, 0x49,
  0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82,
]);

void main() {
  Future<void> pump(WidgetTester tester, EpisodeThumbnail thumb) => tester
      .pumpWidget(MaterialApp(home: Scaffold(body: Center(child: thumb))));

  final play = find.byIcon(Icons.play_arrow_rounded);

  /// 그림 위에 덮는 어두운 막.
  final dim = find.byWidgetPredicate((w) =>
      w is Container &&
      w.decoration is BoxDecoration &&
      (w.decoration as BoxDecoration).color == Colors.black26);

  testWidgets('썸네일이 없으면 빈 칸에 재생 표시, 그림은 없다', (tester) async {
    await pump(
        tester, const EpisodeThumbnail(imageProvider: null, duration: '0:06'));
    expect(find.byType(Image), findsNothing);
    expect(dim, findsNothing, reason: '덮을 그림이 없다');
    // 빈 칸 가운데 하나 + 위에 덮는 재생 표시 하나.
    expect(play, findsNWidgets(2));
    expect(find.text('0:06'), findsOneWidget);
  });

  testWidgets('썸네일이 있으면 정한 크기로 채우고 위에 재생 표시', (tester) async {
    await pump(
        tester,
        EpisodeThumbnail(
            imageProvider: MemoryImage(_png),
            duration: '1:02:03',
            width: 80,
            height: 60));
    final image = tester.widget<Image>(find.byType(Image));
    expect(image.width, 80);
    expect(image.height, 60);
    expect(image.fit, BoxFit.cover);
    expect(image.gaplessPlayback, isTrue, reason: '목록을 다시 그릴 때 깜빡이지 않게');
    expect(play, findsOneWidget);
    expect(dim, findsOneWidget);
    expect(find.text('1:02:03'), findsOneWidget);
  });

  testWidgets('길이를 모르면 아래 글이 없다', (tester) async {
    await pump(
        tester, const EpisodeThumbnail(imageProvider: null, duration: null));
    expect(find.byType(Text), findsNothing);
  });
}
