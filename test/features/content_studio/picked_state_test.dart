// 자막 만들기에서 영상을 고른 뒤 화면(`picked_state`, 정리 잡 반복 465).
//
// 455줄이 한 줄도 안 돌았다(영상 플레이어가 있어야 뜬다며 넘겨 왔다). 반복
// 452의 가짜 `VideoPlayerController`로 띄워, 파형 확대·축소의 한계와 고른 영상
// 지우기 확인을 묶는다. 깨지면 확대가 3초 창 아래로 내려가거나, 묻지 않고
// 고른 영상을 지운다.
//
// 실행: flutter test test/features/content_studio/picked_state_test.dart
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/shared/utils/show_toast.dart';
import 'package:parrokit/features/content-studio/captioning/presentation/widgets/audio_waveform_bar.dart';
import 'package:parrokit/features/content-studio/captioning/presentation/widgets/picked_state.dart';
import 'package:video_player/video_player.dart';

/// 멈춤·자리 옮기기만 적는 플레이어.
class _Player implements VideoPlayerController {
  _Player(Duration duration)
      : value = VideoPlayerValue(
            duration: duration, position: Duration.zero, isInitialized: true);

  final calls = <String>[];

  @override
  VideoPlayerValue value;

  @override
  Future<void> pause() async => calls.add('pause');
  @override
  Future<void> seekTo(Duration position) async => calls.add('seek');
  @override
  void addListener(VoidCallback listener) {}
  @override
  void removeListener(VoidCallback listener) {}
  @override
  int get playerId => 1;

  @override
  dynamic noSuchMethod(Invocation i) =>
      throw UnsupportedError('${i.memberName}');
}

void main() {
  late int removed;

  setUp(() => removed = 0);

  Future<_Player> pump(WidgetTester tester,
      {Duration duration = const Duration(minutes: 1)}) async {
    tester.view.physicalSize = const Size(440, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final player = _Player(duration);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      scaffoldMessengerKey: scaffoldMessengerKey,
      home: Scaffold(
        body: PickedState(
          picked: PlatformFile(name: 'a.mp4', size: 1024, path: '/a.mp4'),
          onReplace: () {},
          onPickFromPhotos: () {},
          onRemove: () => removed++,
          isPlayingInline: false,
          playerController: player,
          onPlayInline: () {},
          onToggleInline: () {},
          onStopInline: () {},
        ),
      ),
    ));
    await tester.pump();
    return player;
  }

  double zoom(WidgetTester tester) =>
      tester.widget<AudioWaveformBar>(find.byType(AudioWaveformBar)).zoomFactor;

  /// 이름표 위의 아이콘 단추를 누른다(이름표 글자는 단추 밖이다).
  Future<void> tapText(WidgetTester tester, String text) async {
    final column =
        find.ancestor(of: find.text(text), matching: find.byType(Column)).first;
    await tester.tap(find.descendant(of: column, matching: find.byType(Icon)));
    await tester.pump(const Duration(milliseconds: 300));
  }

  group('파형 확대·축소', () {
    testWidgets('한 번에 1.25배씩, 창이 3초가 되면 더 못 키운다고 알린다', (tester) async {
      await pump(tester); // 1분 영상: 최대 20배(60초 / 3초)
      expect(zoom(tester), 1.0);
      await tapText(tester, '확대');
      expect(zoom(tester), 1.25);

      for (var i = 0; i < 30 && zoom(tester) < 20; i++) {
        await tapText(tester, '확대');
      }
      expect(zoom(tester), 20.0, reason: '한도에서 멈춘다(넘지 않는다)');
      await tapText(tester, '확대');
      expect(zoom(tester), 20.0);
      expect(find.text('더 이상 확대할 수 없어요.'), findsOneWidget);
    });

    testWidgets('기본 크기에서 축소하면 더 못 줄인다고 알리고, 키운 뒤에는 줄인다', (tester) async {
      await pump(tester);
      await tapText(tester, '축소');
      expect(zoom(tester), 1.0);
      expect(find.text('더 이상 축소할 수 없어요.'), findsOneWidget);

      await tapText(tester, '확대');
      await tapText(tester, '확대');
      await tapText(tester, '축소');
      expect(zoom(tester), 1.25);
    });

    testWidgets('3초 이하 영상은 확대하지 않고 그렇다고 알린다', (tester) async {
      await pump(tester, duration: const Duration(milliseconds: 2500));
      await tapText(tester, '확대');
      expect(zoom(tester), 1.0);
      expect(find.text('이 영상은 3초 미만이라 더 이상 확대할 수 없어요.'), findsOneWidget);
    });
  });

  group('고른 영상 지우기', () {
    Future<void> openDelete(WidgetTester tester) async {
      await tester.tap(find.text('영상 설정'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('영상 지우기'));
      await tester.pumpAndSettle();
    }

    testWidgets('먼저 묻고(영상은 멈춘다), 취소하면 안 지운다', (tester) async {
      final player = await pump(tester);
      await openDelete(tester);
      expect(find.text('지금 고른 영상을 지울까요?'), findsOneWidget);
      expect(player.calls, contains('pause'), reason: '묻는 동안 소리를 멈춘다');
      expect(removed, 0);

      await tester.tap(find.widgetWithText(TextButton, '취소'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(removed, 0);
    });

    testWidgets('지우기를 누르면 창을 닫고 한 번 지운다', (tester) async {
      await pump(tester);
      await openDelete(tester);
      await tester.tap(find.widgetWithText(FilledButton, '지우기'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      expect(removed, 1);
    });
  });
}
