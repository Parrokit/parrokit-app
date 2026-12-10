// 시트 안 알림을 다루는 몫이 **한 곳**에 있다(정리 잡 반복 105).
//
// 토스트·스낵바는 시트 뒤에 깔려 보이지 않는다(5차 390·392). 그래서 문장
// 상세와 낱말 상세가 시트 안에 제 알림을 그려 띄운다. 전에는 그 넷(칸 둘,
// 띄우기, 지우기, 타이머 끄기)이 **두 시트에 똑같이** 있었다.
//
// 실행: flutter test test/features/collection/notice_state_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/collection/shell/presentation/widgets/notice_state.dart';

class _Host extends StatefulWidget {
  const _Host();

  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> with NoticeState<_Host> {
  @override
  void dispose() {
    disposeNotice();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          children: [
            if (notice != null) Text(notice!),
            TextButton(onPressed: () => showNotice('알림'), child: const Text('띄우기')),
            TextButton(onPressed: hideNotice, child: const Text('지우기')),
          ],
        ),
      );
}

void main() {
  testWidgets('띄우면 보인다', (tester) async {
    await tester.pumpWidget(const _Host());
    await tester.tap(find.text('띄우기'));
    await tester.pump();
    expect(find.text('알림'), findsOneWidget);

    // 남은 타이머를 흘려보낸다.
    await tester.pump(NoticeState.noticeDuration);
  });

  testWidgets('잠시 뒤 스스로 사라진다', (tester) async {
    await tester.pumpWidget(const _Host());
    await tester.tap(find.text('띄우기'));
    await tester.pump();

    // 끝나기 직전에는 아직 있다.
    await tester.pump(NoticeState.noticeDuration - const Duration(seconds: 1));
    expect(find.text('알림'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(find.text('알림'), findsNothing);
  });

  testWidgets('누르면 바로 사라진다', (tester) async {
    await tester.pumpWidget(const _Host());
    await tester.tap(find.text('띄우기'));
    await tester.pump();

    await tester.tap(find.text('지우기'));
    await tester.pump();
    expect(find.text('알림'), findsNothing);
    // 타이머까지 꺼야 한다. 안 끄면 아래 pump에서 '아직 도는 타이머'로 터진다.
  });

  // 지웠다가 다시 띄워도 뒤의 알림이 제 시간을 다 받는다.
  //
  // `hideNotice`가 타이머를 끄지 않아도 이 테스트는 통과한다 -
  // `showNotice`가 들고 있는 타이머를 먼저 끄기 때문이다(그 칸은 아직 앞
  // 타이머를 가리킨다). 그래서 `hideNotice`의 끄기는 **바깥에서 안 보이는
  // 겹치는 보장**이다. 아래 '손으로 적어 둔 곳이 없다'에서 소스로 못 박는다.
  testWidgets('누른 뒤 다시 띄우면 제 시간을 다 받는다', (tester) async {
    await tester.pumpWidget(const _Host());
    await tester.tap(find.text('띄우기'));
    await tester.pump();

    await tester.pump(const Duration(seconds: 3));
    await tester.tap(find.text('지우기'));
    await tester.pump();
    await tester.tap(find.text('띄우기'));
    await tester.pump();

    // 앞 타이머가 살아 있으면 1초 뒤(처음 띄운 때로부터 4초)에 사라진다.
    await tester.pump(const Duration(milliseconds: 1500));
    expect(find.text('알림'), findsOneWidget);

    await tester.pump(NoticeState.noticeDuration);
  });

  // 두 번 띄우면 뒤의 것이 제 시간을 다 받아야 한다. 앞 타이머를 안 끄면
  // 뒤 알림이 일찍 사라진다.
  testWidgets('다시 띄우면 시간이 처음부터다', (tester) async {
    await tester.pumpWidget(const _Host());
    await tester.tap(find.text('띄우기'));
    await tester.pump();

    await tester.pump(NoticeState.noticeDuration - const Duration(seconds: 1));
    await tester.tap(find.text('띄우기'));
    await tester.pump();

    // 앞 타이머가 살아 있으면 여기서 사라진다.
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('알림'), findsOneWidget);

    await tester.pump(NoticeState.noticeDuration);
    expect(find.text('알림'), findsNothing);
  });

  // 떠날 때 타이머를 안 끄면 flutter_test가 '아직 도는 타이머'로 터뜨린다.
  testWidgets('떠날 때 타이머를 끈다', (tester) async {
    await tester.pumpWidget(const _Host());
    await tester.tap(find.text('띄우기'));
    await tester.pump();

    await tester.pumpWidget(const SizedBox());
    // 여기서 터지면 disposeNotice가 일을 안 한 것이다.
  });

  group('손으로 적어 둔 곳이 없다', () {
    String code(String path) => File(path)
        .readAsLinesSync()
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');

    // 자리를 이름으로 적으면 목록 밖에 거리가 남아도 통과한다(반복 101).
    // lib 전체를 본다.
    test('알림 칸을 두는 곳이 lib 전체에 한 곳뿐이다', () {
      final owners = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'))
          .where((file) => code(file.path).contains('Timer? noticeTimer'))
          .map((file) => file.path)
          .toList();
      expect(owners, [
        'lib/features/collection/shell/presentation/widgets/notice_state.dart',
      ]);
    });

    test('두 시트가 그 몫을 섞어 쓴다', () {
      for (final path in [
        'lib/features/collection/shell/presentation/widgets/sentence_collection_preview.dart',
        'lib/features/collection/shell/presentation/widgets/word_collection_preview.dart',
      ]) {
        final source = code(path);
        expect(source, contains('with NoticeState<'), reason: path);
        // 띄우기를 다시 적어 두면 안 된다.
        expect(source, isNot(contains('void showNotice(String message)')),
            reason: path);
        // 떠날 때 타이머를 끄는 것은 부르는 쪽 몫이다.
        expect(source, contains('disposeNotice()'), reason: path);
      }
    });

    // `hideNotice`의 타이머 끄기는 바깥에서 안 보인다(`showNotice`가 들고
    // 있는 타이머를 먼저 끄고, 화면을 거둘 때는 `disposeNotice`가 끈다).
    // 그래도 지우는 쪽이 제 뒤를 치우는 것이 맞다 - 고친 사람이 `showNotice`의
    // 끄기를 옮기면 그때 샌다. 그래서 소스로 못 박는다.
    test('누를 때도 타이머를 끈다', () {
      final source = code(
          'lib/features/collection/shell/presentation/widgets/notice_state.dart');
      final at = source.indexOf('void hideNotice()');
      expect(at, greaterThan(0));
      final body = source.substring(at, source.indexOf('}', at));
      expect(body, contains('noticeTimer?.cancel();'));
    });

    // dispose를 가로채지 않는다. 문장 쪽 dispose는 메모 저장이 섞여 있어
    // 끄는 차례가 있다.
    test('mixin이 dispose를 가로채지 않는다', () {
      final source = code(
          'lib/features/collection/shell/presentation/widgets/notice_state.dart');
      expect(source, isNot(contains('void dispose()')));
      expect(source, contains('void disposeNotice()'));
    });
  });
}
