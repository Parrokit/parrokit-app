// Google Drive 연동 해제를 묻는 창(정리 잡 반복 339).
//
// `confirmAndDisconnectGoogleDrive`는 더보기의 저장 용량과 보관함 폴더 화면이
// 같이 쓰는 한 곳인데, 테스트는 글만 봤고(`drive_disconnect_text_test`) 이
// 함수는 한 줄도 돌지 않았다. 해제는 Drive에 있던 파일을 모두 이 기기로 옮기고
// 계정을 떼는 큰 일이다. 깨지면 조용하다 - 취소했는데 해제가 돌거나, 실패했는데
// '해제했어요'라고 알린다.
//
// 실행: flutter test test/features/collection/drive_disconnect_confirm_test.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/utils/show_toast.dart';
import 'package:parrokit/core/state/provider/clip_provider.dart';
import 'package:parrokit/features/collection/shared/drive_disconnect.dart';
import 'package:provider/provider.dart';

class _Clips extends ChangeNotifier implements ClipProvider {
  int disconnects = 0;
  bool succeed = true;

  /// 해제가 끝나는 때를 테스트가 정하고 싶을 때.
  Completer<bool>? hold;

  @override
  Future<bool> disconnectGoogleDrive() {
    disconnects++;
    return hold?.future ?? Future.value(succeed);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Clips clips;

  setUp(() => clips = _Clips());

  /// 단추 하나짜리 화면. 누르면 해제를 묻는다.
  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(ChangeNotifierProvider<ClipProvider>.value(
      value: clips,
      child: MaterialApp(
        scaffoldMessengerKey: scaffoldMessengerKey,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => confirmAndDisconnectGoogleDrive(context),
              child: const Text('해제 묻기'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('해제 묻기'));
    await tester.pumpAndSettle();
  }

  testWidgets('무슨 일이 일어나는지 적고, 취소와 연동 해제를 준다', (tester) async {
    await open(tester);
    expect(find.text(driveDisconnectTitle), findsOneWidget);
    expect(find.text(driveDisconnectBody), findsOneWidget);
    expect(find.widgetWithText(TextButton, driveDisconnectCancelLabel),
        findsOneWidget);
    expect(find.widgetWithText(FilledButton, driveDisconnectConfirmLabel),
        findsOneWidget);
    expect(clips.disconnects, 0, reason: '묻기만 했다');
  });

  testWidgets('취소하면 해제하지 않고 아무 말도 안 한다', (tester) async {
    await open(tester);
    await tester.tap(find.text(driveDisconnectCancelLabel));
    await tester.pumpAndSettle();

    expect(clips.disconnects, 0);
    expect(find.text(driveDisconnectTitle), findsNothing);
    expect(find.text(driveDisconnectedMessage), findsNothing);
    expect(find.text(driveDisconnectFailedMessage), findsNothing);
  });

  // 창 밖을 눌러 닫는 것도 '안 한다'다.
  testWidgets('창 밖을 눌러 닫아도 해제하지 않는다', (tester) async {
    await open(tester);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    expect(find.text(driveDisconnectTitle), findsNothing);
    expect(clips.disconnects, 0);
  });

  testWidgets('연동 해제를 누르면 한 번 해제하고 됐다고 알린다', (tester) async {
    await open(tester);
    await tester.tap(find.text(driveDisconnectConfirmLabel));
    await tester.pumpAndSettle();

    expect(clips.disconnects, 1);
    expect(find.text(driveDisconnectedMessage), findsOneWidget);
    expect(find.text(driveDisconnectFailedMessage), findsNothing);
  });

  testWidgets('해제하지 못했으면 됐다고 하지 않고 실패를 알린다', (tester) async {
    clips.succeed = false;
    await open(tester);
    await tester.tap(find.text(driveDisconnectConfirmLabel));
    await tester.pumpAndSettle();

    expect(clips.disconnects, 1);
    expect(find.text(driveDisconnectFailedMessage), findsOneWidget);
    expect(find.text(driveDisconnectedMessage), findsNothing);
  });

  // 파일을 옮기는 동안은 오래 걸린다. 그 사이에 화면이 사라졌으면 알리지
  // 않는다(사라진 화면의 context를 쓰지 않는다).
  testWidgets('해제가 끝나기 전에 화면이 사라졌으면 알리지 않는다', (tester) async {
    clips.hold = Completer<bool>();
    await open(tester);
    await tester.tap(find.text(driveDisconnectConfirmLabel));
    await tester.pumpAndSettle();
    expect(clips.disconnects, 1);

    await tester.pumpWidget(MaterialApp(
      scaffoldMessengerKey: scaffoldMessengerKey,
      home: const Scaffold(body: Text('다른 화면')),
    ));
    clips.hold!.complete(true);
    await tester.pumpAndSettle();

    expect(find.text(driveDisconnectedMessage), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
