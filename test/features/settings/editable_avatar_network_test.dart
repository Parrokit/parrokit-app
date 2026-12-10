// 프로필 사진이 주소(Firebase Storage 등)일 때의 그림(정리 잡 반복 508).
//
// 창과 기기 파일은 `editable_avatar_test`가 본다. 남은 것은 주소로 받는
// 사진: 그 주소를 받은 크기대로 그리고, 받는 동안 반짝이 자리, 못 받으면
// (예전에 저장된 SVG 주소 등) 크기에 맞춘 사람 그림. 사람 그림 크기는 칸의
// 0.55배다.
//
// 실행: flutter test test/features/settings/editable_avatar_network_test.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/features/settings/more/presentation/widgets/editable_avatar.dart';
import 'package:shimmer/shimmer.dart';

const _url = 'https://storage.example/u1/profile.jpg';

void main() {
  Future<void> pump(WidgetTester tester, String? photoUrl,
      {double size = 100}) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Center(child: EditableAvatar(photoUrl: photoUrl, size: size)),
      ),
    ));
  }

  testWidgets('주소면 그 주소를 받은 크기대로 그리고 사람 그림은 없다', (tester) async {
    await pump(tester, _url);
    final image =
        tester.widget<CachedNetworkImage>(find.byType(CachedNetworkImage));
    expect(image.imageUrl, _url);
    expect(image.width, 100);
    expect(image.height, 100);
    expect(image.fit, BoxFit.cover);
    expect(find.byIcon(Icons.person_outline), findsNothing);
  });

  testWidgets('받는 동안 반짝이 자리, 못 받으면 칸에 맞춘 사람 그림', (tester) async {
    await pump(tester, _url);
    final image =
        tester.widget<CachedNetworkImage>(find.byType(CachedNetworkImage));
    final ctx = tester.element(find.byType(CachedNetworkImage));
    expect(image.placeholder!(ctx, _url), isA<Shimmer>());

    final error = image.errorWidget!(ctx, _url, Exception('svg'));
    await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: Scaffold(body: error)));
    final icon = tester.widget<Icon>(find.byIcon(Icons.person_outline));
    expect(icon.size, closeTo(55, 1e-9));
    expect(icon.color, AppTheme.light.colorScheme.onSurfaceVariant);
  });

  testWidgets('사진이 없을 때의 사람 그림도 칸 크기를 따른다', (tester) async {
    await pump(tester, null, size: 40);
    expect(tester.widget<Icon>(find.byIcon(Icons.person_outline)).size,
        closeTo(22, 1e-9));
  });
}
