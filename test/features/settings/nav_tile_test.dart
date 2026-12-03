// 더보기의 한 줄짜리 메뉴(정리 잡 반복 431).
//
// 데이터·정보·구독·충전·광고 제거 칸이 다 이 줄을 쓴다. 이름·설명·오른쪽
// (따로 준 것이 먼저, 없으면 화살표)·위험 색을 정한다. 테스트 파일이 없었다.
// 깨지면 여러 칸이 한꺼번에 어긋난다.
//
// 실행: flutter test test/features/settings/nav_tile_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/shared/theme/app_tokens.dart';
import 'package:parrokit/features/settings/more/presentation/widgets/nav_tile.dart';

void main() {
  late int taps;
  setUp(() => taps = 0);

  Future<void> pump(WidgetTester tester, NavTile tile) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(body: tile),
    ));
  }

  final arrow = find.byIcon(Icons.chevron_right_rounded);

  testWidgets('이름·설명과 화살표를 보이고, 누르면 알린다', (tester) async {
    await pump(
        tester,
        NavTile(
          icon: Icons.storage_rounded,
          title: '저장 용량',
          subtitle: '기기와 서버',
          onTap: () => taps++,
        ));
    expect(find.text('저장 용량'), findsOneWidget);
    expect(find.text('기기와 서버'), findsOneWidget);
    expect(arrow, findsOneWidget);

    await tester.tap(find.text('저장 용량'));
    expect(taps, 1);
  });

  testWidgets('설명이 없으면 이름 한 줄만', (tester) async {
    await pump(
        tester, const NavTile(icon: Icons.storage_rounded, title: '저장 용량'));
    expect(find.byType(Text), findsOneWidget);
  });

  testWidgets('오른쪽은 따로 준 것이 먼저이고, 그때는 화살표가 없다', (tester) async {
    await pump(
        tester,
        const NavTile(
          icon: Icons.cloud_outlined,
          title: '백업',
          trailing: Text('연결됨'),
        ));
    expect(find.text('연결됨'), findsOneWidget);
    expect(arrow, findsNothing);
  });

  testWidgets('화살표를 끄면 오른쪽이 비어 있다', (tester) async {
    await pump(tester,
        const NavTile(icon: Icons.info_outline, title: '버전', showArrow: false));
    expect(arrow, findsNothing);
  });

  testWidgets('위험한 줄은 이름을 위험 색으로', (tester) async {
    await pump(
        tester,
        const NavTile(
            icon: Icons.delete_outline, title: '계정 지우기', danger: true));
    final ctx = tester.element(find.text('계정 지우기'));
    expect(tester.widget<Text>(find.text('계정 지우기')).style!.color,
        ctx.tokens.danger);

    await pump(tester, const NavTile(icon: Icons.info_outline, title: '정보'));
    final normal = tester.element(find.text('정보'));
    expect(tester.widget<Text>(find.text('정보')).style!.color,
        Theme.of(normal).colorScheme.onSurface);
  });
}
