// 구글 목소리 고르기 창의 '등급 → 성별 → 목소리'(정리 잡 반복 426).
//
// 서버가 준 목소리 목록을 이름(`<언어>-<등급>-<글자>`)으로 갈라, 우리가 파는
// 등급(Standard·WaveNet)만 남기고, 지금 목소리의 등급·성별로 연다. 목록이
// 들어오는 것과 실패·다시 시도는 `tts_voice_load_test`가 보지만, 이 고르는
// 길은 테스트에 안 닿았다(36%). 깨지면 엉뚱한 등급(값이 다른 목소리)을 고르게
// 되거나, 고른 목소리가 아닌 것으로 만든다.
//
// 실행: flutter test test/features/content_studio/tts_voice_picker_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/state/provider/user_provider.dart';
import 'package:parrokit/features/content-studio/tts/domain/repositories/tts_generation_repository.dart';
import 'package:parrokit/features/content-studio/tts/domain/usecases/generate_tts_usecase.dart';
import 'package:parrokit/features/content-studio/tts/presentation/providers/tts_provider.dart';
import 'package:parrokit/features/content-studio/tts/presentation/widgets/tts_voice_selection_sheet.dart';

class _User extends Fake implements UserProvider {}

class _Repo implements TtsGenerationRepository {
  _Repo(this.voices);
  final List<Map<String, dynamic>> voices;

  @override
  Future<List<Map<String, dynamic>>> listVoices(String languageCode) async =>
      voices;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Map<String, dynamic> _v(String name, String gender) =>
    {'name': name, 'ssmlGender': gender};

final _voices = [
  _v('en-US-Standard-A', 'FEMALE'),
  _v('en-US-Standard-B', 'MALE'),
  _v('en-US-Standard-C', 'FEMALE'),
  _v('en-US-Wavenet-B', 'MALE'),
  _v('en-US-Wavenet-D', 'MALE'),
  _v('en-US-Wavenet-F', 'FEMALE'),
  // 우리가 팔지 않는 등급과 이름 꼴이 아닌 것은 빠진다.
  _v('en-US-Chirp3-HD-A', 'FEMALE'),
  _v('broken', 'MALE'),
];

void main() {
  Future<TtsProvider> open(WidgetTester tester,
      {List<Map<String, dynamic>>? voices, String? current}) async {
    tester.view.physicalSize = const Size(440, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final vm = TtsProvider(
        userProvider: _User(),
        useCase: GenerateTtsUseCase(_Repo(voices ?? _voices)));
    addTearDown(vm.dispose);
    if (current != null) vm.updateVoiceId(current);
    await tester.runAsync(vm.fetchAvailableVoices);

    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => TtsVoiceSelectionSheet(provider: vm),
            ),
            child: const Text('열기'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('열기'));
    await tester.pumpAndSettle();
    return vm;
  }

  List<String> voiceRows(WidgetTester tester) => [
        for (final tile in tester.widgetList<ListTile>(find.byType(ListTile)))
          (tile.title as Text).data!,
      ];

  testWidgets('파는 등급만 차례대로 보이고, 모르는 목소리는 첫 등급·첫 성별로 연다', (tester) async {
    await open(tester, current: 'nobody');
    expect(find.text('Standard'), findsOneWidget);
    expect(find.text('WaveNet'), findsOneWidget);
    expect(find.textContaining('HD'), findsNothing);
    expect(tester.getTopLeft(find.text('Standard')).dy,
        lessThan(tester.getTopLeft(find.text('WaveNet')).dy));
    // 성별은 이름 차례(FEMALE이 앞). 목록은 여성 A·C.
    expect(voiceRows(tester), ['여성 A', '여성 C']);
  });

  testWidgets('지금 목소리가 안 파는 등급이면 그 목소리들을 띄우지 않는다', (tester) async {
    await open(tester, current: 'en-US-Chirp3-HD-A');
    expect(voiceRows(tester), ['여성 A', '여성 C']);
    // 목소리 줄에는 고른 표시가 없다(등급 칸의 표시는 따로다).
    expect(
        tester
            .widgetList<ListTile>(find.byType(ListTile))
            .where((t) => t.trailing != null),
        isEmpty);
  });

  testWidgets('지금 목소리의 등급·성별로 열고 그 줄에 표시한다', (tester) async {
    await open(tester, current: 'en-US-Wavenet-D');
    expect(voiceRows(tester), ['남성 B', '남성 D']);
    final checked = find.ancestor(
        of: find.byIcon(Icons.check_circle_rounded),
        matching: find.byType(ListTile));
    expect((tester.widget<ListTile>(checked).title as Text).data, '남성 D');
  });

  testWidgets('등급을 바꾸면 그 등급의 첫 성별로 바뀐다', (tester) async {
    await open(tester, current: 'en-US-Standard-B');
    expect(voiceRows(tester), ['남성 B']);
    await tester.tap(find.text('WaveNet'));
    await tester.pumpAndSettle();
    expect(voiceRows(tester), ['여성 F']);

    await tester.tap(find.widgetWithText(ChoiceChip, '남성'));
    await tester.pumpAndSettle();
    expect(voiceRows(tester), ['남성 B', '남성 D']);
  });

  testWidgets('목소리를 누르면 그 목소리로 바꾸고 창을 닫는다', (tester) async {
    final vm = await open(tester, current: 'en-US-Wavenet-D');
    await tester.tap(find.text('남성 B'));
    await tester.pumpAndSettle();
    expect(vm.voiceId, 'en-US-Wavenet-B');
    expect(find.byType(TtsVoiceSelectionSheet), findsNothing);
  });

  testWidgets('파는 등급의 목소리가 하나도 없으면 그렇게 알린다', (tester) async {
    await open(tester,
        voices: [_v('en-US-Chirp3-HD-A', 'FEMALE'), _v('broken', 'MALE')]);
    expect(find.text('고를 수 있는 목소리가 없어요.'), findsOneWidget);
    expect(find.byType(ListTile), findsNothing);
  });
}
