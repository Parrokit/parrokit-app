// 음성 만들기의 설정 줄(언어·모델·목소리)(정리 잡 반복 430).
//
// 이름·지금 값·(누를 수 있으면) 아래 화살표를 한 줄에 둔다. 테스트 파일이
// 없었다. 화살표는 '누르면 고르는 창이 열린다'는 표시라, 누를 수 없는 줄에
// 붙으면 눌러도 아무 일이 없는 단추가 된다.
//
// 쓰는 곳 없는 갈래: 제목이 '목소리'면 누를 수 없어도 화살표를 붙인다. 그런데
// '목소리' 줄 셋(구글·ElevenLabs·Gemini)이 모두 누르는 길을 넘긴다 - 닿는
// 곳이 없다(반복 430, 지우지 않았다). 아래 마지막 테스트가 지금 동작을 적는다.
//
// 실행: flutter test test/features/content_studio/tts_option_row_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/features/content-studio/tts/presentation/widgets/tts_option_row.dart';

void main() {
  late int taps;
  setUp(() => taps = 0);

  Future<void> pump(WidgetTester tester,
      {String title = '언어',
      bool tappable = true,
      bool gemini = false,
      Color? accent}) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: TtsOptionRow(
          icon: Icons.language_rounded,
          title: title,
          value: '영어',
          accentColor: accent,
          isGemini: gemini,
          onTap: tappable ? () => taps++ : null,
        ),
      ),
    ));
  }

  final chevron = find.byIcon(Icons.keyboard_arrow_down_rounded);

  testWidgets('이름과 지금 값을 한 줄에, 누르면 알린다', (tester) async {
    await pump(tester);
    expect(find.text('언어'), findsOneWidget);
    expect(find.text('영어'), findsOneWidget);
    expect(tester.getTopLeft(find.text('언어')).dx,
        lessThan(tester.getTopLeft(find.text('영어')).dx));
    expect(chevron, findsOneWidget);

    await tester.tap(find.text('영어'));
    expect(taps, 1);
  });

  testWidgets('누를 수 없으면 화살표가 없다', (tester) async {
    await pump(tester, tappable: false);
    expect(chevron, findsNothing);
  });

  testWidgets('아이콘은 정한 색, Gemini면 무지개 덧칠', (tester) async {
    await pump(tester, accent: Colors.teal);
    expect(tester.widget<Icon>(find.byIcon(Icons.language_rounded)).color,
        Colors.teal);
    expect(find.byType(ShaderMask), findsNothing);

    await pump(tester, gemini: true);
    expect(find.byType(ShaderMask), findsOneWidget);
  });

  testWidgets('지금 동작(쓰는 곳 없는 갈래): 제목이 목소리면 눌리지 않아도 화살표', (tester) async {
    await pump(tester, title: '목소리', tappable: false);
    expect(chevron, findsOneWidget);
  });
}
