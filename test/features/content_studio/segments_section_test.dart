// 자막 구간 고르기·더하기·지우기와 A·B 단추(정리 잡 반복 379).
//
// 클립을 만들거나 고칠 때 자막을 구간마다 적는 자리다
// (`segments_section` 311줄·`segment_card` 271줄, 화면 테스트 없음 —
// 있던 것은 소스 글자만 본다). 틀리면 적어 둔 자막이 조용히 사라진다:
// - 보고 있는 구간이 아니라 옆 구간이 지워진다
// - 구간 #3을 눌렀는데 #2의 칸에 적힌다
// - A·B가 다른 구간의 시각을 바꾼다
//
// 구간 로직은 진짜(`EditSegmentMixin`)를 쓰고, 나머지 Provider는 비워 둔다.
//
// 실행: flutter test test/features/content_studio/segments_section_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_player/video_player.dart';

import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/shared/utils/show_toast.dart';
import 'package:parrokit/features/content-studio/captioning/presentation/providers/captioning_provider.dart';
import 'package:parrokit/features/content-studio/captioning/presentation/providers/mixins/edit_segment_mixin.dart';
import 'package:parrokit/features/content-studio/captioning/presentation/sections/segments_section.dart';
import 'package:parrokit/features/content-studio/captioning/presentation/widgets/segment_card.dart';
import 'package:parrokit/features/content-studio/captioning/presentation/widgets/labeled_text_field.dart';
import 'package:parrokit/features/content-studio/captioning/presentation/widgets/time_triplet_field.dart';

class _Vm extends ChangeNotifier
    with EditSegmentMixin
    implements CaptioningProvider {
  @override
  final durationCtl = TextEditingController();

  bool stt = false;

  @override
  bool get isSttProcessing => stt;

  /// 검사를 부른 구간 번호.
  final validated = <int>[];

  @override
  bool validateSegmentAt(int index) {
    validated.add(index);
    return super.validateSegmentAt(index);
  }

  void setStt(bool value) {
    stt = value;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation i) =>
      throw UnsupportedError('${i.memberName}');
}

/// 지금 보고 있는 자리만 알려 주는 플레이어.
class _Player implements VideoPlayerController {
  _Player(int positionMs, {bool ready = true})
      : value = VideoPlayerValue(
          duration: const Duration(minutes: 5),
          position: Duration(milliseconds: positionMs),
          isInitialized: ready,
        );

  @override
  VideoPlayerValue value;

  @override
  dynamic noSuchMethod(Invocation i) =>
      throw UnsupportedError('${i.memberName}');
}

void main() {
  late _Vm vm;

  setUp(() {
    vm = _Vm();
    // 구간 셋. 사이에 틈이 있어 검사가 시각을 옮기지 않는다.
    const seed = [
      ('00:00.500', '00:01.900', 'one', '하나', '원'),
      ('00:02.000', '00:03.900', 'two', '둘', '투'),
      ('00:04.000', '00:06.500', 'three', '셋', '쓰리'),
    ];
    for (var i = 0; i < seed.length; i++) {
      vm.addSegment();
      final (start, end, original, ko, pron) = seed[i];
      vm.setSegmentAt(i,
          start: start, end: end, original: original, pron: pron, ko: ko);
    }
  });

  tearDown(() => vm.disposeSegmentForms());

  Future<void> open(WidgetTester tester, {VideoPlayerController? player}) =>
      tester.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        scaffoldMessengerKey: scaffoldMessengerKey,
        home: Scaffold(
          body: SingleChildScrollView(
            child: ListenableBuilder(
              listenable: vm,
              builder: (context, _) =>
                  SegmentsSection(vm: vm, playerController: player),
            ),
          ),
        ),
      ));

  Finder originalField(int index) => find.byWidgetPredicate((w) =>
      w is TextField && w.controller == vm.segmentForms[index].originalCtl);

  /// 카드가 보여 주는 구간 번호(없으면 -1).
  int shown() {
    for (var i = 0; i < vm.segmentForms.length; i++) {
      if (originalField(i).evaluate().isNotEmpty) return i;
    }
    return -1;
  }

  List<String> originals() =>
      [for (final f in vm.segmentForms) f.originalCtl.text];

  Future<void> select(WidgetTester tester, int number) async {
    await tester.tap(find.text('구간 #$number'));
    await tester.pumpAndSettle();
  }

  Future<void> delete(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pumpAndSettle();
  }

  Future<void> tapLabel(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  group('구간 고르기', () {
    testWidgets('구간마다 칩이 있고 처음에는 첫 구간의 카드가 보인다', (tester) async {
      await open(tester);

      for (final label in ['구간 #1', '구간 #2', '구간 #3', '+ 추가']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('구간 #4'), findsNothing);
      expect(shown(), 0);
      expect(find.text('one'), findsOneWidget);
      expect(find.text('하나'), findsOneWidget);
    });

    testWidgets('칩을 누르면 그 구간의 카드가 뜨고, 적은 글은 그 구간에만 들어간다', (tester) async {
      await open(tester);
      await select(tester, 3);

      expect(shown(), 2);
      expect(find.text('three'), findsOneWidget);
      expect(find.text('one'), findsNothing);

      await tester.enterText(originalField(2), 'three!');
      expect(originals(), ['one', 'two', 'three!']);

      await select(tester, 2);
      expect(shown(), 1);
      expect(find.text('둘'), findsOneWidget);
    });

    testWidgets('원문·해석·발음 칸은 보고 있는 구간의 제 칸에 묶인다', (tester) async {
      await open(tester);
      await select(tester, 2);

      TextEditingController? under(String label) => tester
          .widget<TextField>(find.descendant(
              of: find.widgetWithText(LabeledTextField, label),
              matching: find.byType(TextField)))
          .controller;
      final form = vm.segmentForms[1];
      expect(under('원문'), same(form.originalCtl));
      expect(under('해석'), same(form.koCtl));
      expect(under('발음'), same(form.pronCtl));
      expect(find.text('투'), findsOneWidget);
    });
  });

  group('구간 더하기', () {
    testWidgets('맨 뒤에 하나 더하고 그 구간으로 간다. 시작은 앞 구간의 끝이다', (tester) async {
      await open(tester);
      await tapLabel(tester, '+ 추가');

      expect(vm.segmentForms, hasLength(4));
      expect(find.text('구간 #4'), findsOneWidget);
      expect(shown(), 3);
      expect(vm.segmentForms[3].startCtl.text, '00:06.500');
      expect(vm.segmentForms[3].originalCtl.text, isEmpty);
      // 있던 것은 그대로다.
      expect(originals().take(3), ['one', 'two', 'three']);
    });

    testWidgets('다른 구간을 보고 있어도 맨 뒤에 더한다', (tester) async {
      await open(tester);
      await select(tester, 1);
      await tapLabel(tester, '+ 추가');

      expect(originals(), ['one', 'two', 'three', '']);
      expect(shown(), 3);
    });
  });

  group('구간 지우기', () {
    testWidgets('보고 있는 구간만 지우고 바로 앞 구간으로 간다', (tester) async {
      await open(tester);
      await select(tester, 2);
      await delete(tester);

      expect(originals(), ['one', 'three']);
      expect(shown(), 0);
      expect(find.text('one'), findsOneWidget);
      expect(find.text('구간 #3'), findsNothing);
    });

    testWidgets('첫 구간을 지우면 새 첫 구간이 보인다', (tester) async {
      await open(tester);
      await delete(tester);

      expect(originals(), ['two', 'three']);
      expect(shown(), 0);
      expect(find.text('two'), findsOneWidget);
    });

    testWidgets('마지막 구간을 지우면 그 앞 구간이 보인다', (tester) async {
      await open(tester);
      await select(tester, 3);
      await delete(tester);

      expect(originals(), ['one', 'two']);
      expect(shown(), 1);
      expect(find.text('two'), findsOneWidget);
    });

    testWidgets('하나 남은 구간은 지우지 않고 알린다', (tester) async {
      await open(tester);
      await delete(tester);
      await delete(tester);
      expect(originals(), ['three']);

      await delete(tester);

      expect(originals(), ['three']);
      expect(shown(), 0);
      expect(find.text(lastSegmentDeleteBlockedMessage), findsOneWidget);
      // Provider에도 같은 막음이 있고, 이제 같은 말을 쓴다(2026-12-03).
      // 화면이 먼저 막으므로 알림은 한 번만 뜬다.
    });
  });

  group('자동 자막을 만드는 동안', () {
    testWidgets('더하기·지우기·입력이 막히고, 끝나면 풀린다', (tester) async {
      await open(tester);
      vm.setStt(true);
      await tester.pumpAndSettle();

      await tapLabel(tester, '+ 추가');
      expect(vm.segmentForms, hasLength(3));
      expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);
      expect(find.text('지우기'), findsNothing);
      // 카드 맨 바깥의 막음.
      IgnorePointer cardGate() => tester.widget<IgnorePointer>(find
          .descendant(
              of: find.byType(SegmentCard),
              matching: find.byType(IgnorePointer))
          .first);
      expect(cardGate().ignoring, isTrue);

      vm.setStt(false);
      await tester.pumpAndSettle();
      expect(cardGate().ignoring, isFalse);
      expect(find.text('지우기'), findsOneWidget);
      await tapLabel(tester, '+ 추가');
      expect(vm.segmentForms, hasLength(4));
    });

    testWidgets('구간 칩은 눌러서 볼 수 있다', (tester) async {
      await open(tester);
      vm.setStt(true);
      await tester.pumpAndSettle();
      await select(tester, 2);

      expect(shown(), 1);
    });
  });

  group('A·B 단추', () {
    String start(int i) => vm.segmentForms[i].startCtl.text;
    String end(int i) => vm.segmentForms[i].endCtl.text;

    testWidgets('A는 지금 보고 있는 자리를 보고 있는 구간의 시작에 넣고 그 구간을 검사한다', (tester) async {
      await open(tester, player: _Player(3200));
      await select(tester, 2);
      await tapLabel(tester, 'A');

      expect(start(1), '00:03.200');
      expect(end(1), '00:03.900');
      expect(vm.validated, [1]);
      // 옆 구간은 그대로다.
      expect([start(0), end(0), start(2), end(2)],
          ['00:00.500', '00:01.900', '00:04.000', '00:06.500']);
    });

    testWidgets('B는 지금 보고 있는 자리를 끝에 넣는다', (tester) async {
      await open(tester, player: _Player(3500));
      await select(tester, 2);
      await tapLabel(tester, 'B');

      expect(start(1), '00:02.000');
      expect(end(1), '00:03.500');
      expect(vm.validated, [1]);
    });

    testWidgets('A가 B보다 뒤면 B도 따라 옮기고 까닭을 알린다', (tester) async {
      await open(tester, player: _Player(7000));
      await select(tester, 3);
      await tapLabel(tester, 'A');

      expect(start(2), '00:07.000');
      expect(end(2), '00:07.050');
      expect(find.text('B는 A보다 뒤여야 해서 B를 A 바로 뒤로 옮겼어요.'), findsOneWidget);
    });

    testWidgets('B가 A보다 앞이면 A도 따라 옮긴다', (tester) async {
      await open(tester, player: _Player(200));
      await tapLabel(tester, 'B');

      expect(start(0), '00:00.200');
      expect(end(0), '00:00.250');
    });

    testWidgets('시각 칸을 고치고 나가면 보고 있는 구간에 넣고 그 구간을 검사한다', (tester) async {
      await open(tester);
      await select(tester, 2);

      /// 시작(0)·끝(1) 칸의 '초' 자리.
      Finder seconds(int which) => find
          .descendant(
              of: find.byType(TimeTripletField).at(which),
              matching: find.byType(TextField))
          .at(1);

      // 끝 03.900 → 02.900
      await tester.tap(seconds(1));
      await tester.pump();
      await tester.enterText(seconds(1), '2');
      await tester.tap(originalField(1));
      await tester.pumpAndSettle();
      expect(end(1), '00:02.900');
      expect(vm.validated, isNotEmpty);
      expect(vm.validated.toSet(), {1});

      // 시작 02.000 → 02.500이 아니라 '초'만: 02 → 01은 앞 구간과 겹쳐 되밀린다.
      vm.validated.clear();
      await tester.tap(seconds(0));
      await tester.pump();
      await tester.enterText(seconds(0), '1');
      await tester.tap(originalField(1));
      await tester.pumpAndSettle();
      expect(vm.validated.toSet(), {1});
      // 앞 구간의 끝(01.900)에서 0.05초 뒤로 옮긴다.
      expect(start(1), '00:01.950');
      expect(find.text('앞뒤 구간과 겹치지 않게 시각을 옮겼어요.'), findsOneWidget);
    });

    testWidgets('영상이 준비되지 않았으면 바꾸지 않고 알린다', (tester) async {
      await open(tester, player: _Player(3200, ready: false));
      await tapLabel(tester, 'A');
      await tapLabel(tester, 'B');

      expect([start(0), end(0)], ['00:00.500', '00:01.900']);
      expect(vm.validated, isEmpty);
      expect(find.text('재생 위치를 확인하지 못했어요.'), findsOneWidget);
    });

    testWidgets('영상이 없어도 바꾸지 않고 알린다', (tester) async {
      await open(tester);
      await tapLabel(tester, 'A');

      expect(start(0), '00:00.500');
      expect(find.text('재생 위치를 확인하지 못했어요.'), findsOneWidget);
    });
  });

  // 자동 자막이 구간 수를 줄여 보던 구간이 사라지면 남은 마지막 구간을
  // 보여 준다. 전에는 카드가 안 떠서 칩을 눌러야 돌아왔다(반복 379에서 찾음).
  testWidgets('보던 구간이 밖에서 사라지면 남은 마지막 구간의 카드가 보인다', (tester) async {
    await open(tester);
    await select(tester, 3);

    vm.ensureSegmentFormsLength(2);
    await tester.pumpAndSettle();
    expect(find.text('구간 #3'), findsNothing);
    expect(shown(), 1);

    vm.ensureSegmentFormsLength(1);
    await tester.pumpAndSettle();
    expect(shown(), 0);
    expect(find.text('one'), findsOneWidget);

    // 다시 늘어나도 보던 자리(첫 구간)에 머문다.
    vm.ensureSegmentFormsLength(3);
    await tester.pumpAndSettle();
    expect(shown(), 0);
  });
}
