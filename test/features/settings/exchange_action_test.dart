// 환전소에서 '환전하기'를 누르면 무엇을 얼마로 바꾸는지(정리 잡 반복 352).
//
// 이 화면은 돈이 움직이는 자리인데 글귀·미리보기·칩만 묶여 있었고, 누른 뒤는
// 한 줄도 돌지 않았다. 여기서 틀리면
// - 패롯 2개를 냈는데 크래커 2개만 받는다(비율이 빠졌다)
// - 실패해 다시 눌렀는데 요청 id가 달라 **두 번 바뀐다**
// - 도는 동안 한 번 더 눌려 두 번 나간다
// - 성공했는데 화면을 먼저 닫았다고 '환전하지 못했어요'가 뜬다
//
// 실행: flutter test test/features/settings/exchange_action_test.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/shared/utils/action_failed_text.dart';
import 'package:parrokit/core/shared/utils/show_toast.dart';
import 'package:parrokit/core/state/provider/user_provider.dart';
import 'package:parrokit/data/models/user.dart';
import 'package:parrokit/features/settings/more/presentation/exchange_screen.dart';

typedef _Call = ({int deduct, int add, bool parrotsToCrackers, String id});

/// 환전 요청을 적어만 두는 가짜 지갑. 패롯 4개, 크래커 44,900개를 가졌다.
class _Wallet extends ChangeNotifier implements UserProvider {
  final calls = <_Call>[];

  /// 다음 환전이 던질 것. null이면 성공한다.
  Object? failure;

  /// 채워 두면 환전이 이것이 끝날 때까지 돈다.
  Completer<void>? gate;

  @override
  AppUser? get currentUser =>
      AppUser(id: 'u1', parrots: 4, crackers: 44900, subParrots: 0);

  @override
  Future<void> exchangeCurrency({
    required int amountToDeduct,
    required int amountToAdd,
    required bool isParrotsToCrackers,
    required String requestId,
  }) async {
    calls.add((
      deduct: amountToDeduct,
      add: amountToAdd,
      parrotsToCrackers: isParrotsToCrackers,
      id: requestId,
    ));
    await gate?.future;
    final error = failure;
    if (error != null) throw error;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Wallet wallet;

  setUp(() => wallet = _Wallet());

  /// 앞 화면에서 환전소로 들어간다. 닫히면 앞 화면('더보기')이 보인다.
  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(440, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ChangeNotifierProvider<UserProvider>.value(
      value: wallet,
      child: MaterialApp(
        theme: AppTheme.light,
        scaffoldMessengerKey: scaffoldMessengerKey,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ExchangeScreen())),
                child: const Text('더보기'),
              ),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('더보기'));
    await tester.pumpAndSettle();
    expect(find.byType(ExchangeScreen), findsOneWidget);
  }

  Future<void> enter(WidgetTester tester, String amount) async {
    await tester.enterText(find.byType(TextField), amount);
    await tester.pump();
  }

  Future<void> toCrackersToParrots(WidgetTester tester) async {
    await tester.tap(find.text('크래커 → 패롯'));
    await tester.pumpAndSettle();
  }

  Finder button() => find.widgetWithText(ElevatedButton, '환전하기');

  Future<void> press(WidgetTester tester) async {
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  bool enabled(WidgetTester tester) =>
      tester.widget<ElevatedButton>(find.byType(ElevatedButton)).onPressed !=
      null;

  group('얼마를 내고 얼마를 받는가', () {
    testWidgets('패롯 2개는 크래커 2,000개로 바꾼다', (tester) async {
      await open(tester);
      await enter(tester, '2');
      await press(tester);

      expect(wallet.calls, hasLength(1));
      final call = wallet.calls.single;
      expect(call.deduct, 2);
      expect(call.add, 2 * exchangeRate);
      expect(call.parrotsToCrackers, isTrue);
      expect(call.id, isNotEmpty);
    });

    testWidgets('크래커 3,000개는 패롯 3개로 바꾼다', (tester) async {
      await open(tester);
      await toCrackersToParrots(tester);
      await enter(tester, '3000');
      await press(tester);

      expect(wallet.calls, hasLength(1));
      final call = wallet.calls.single;
      expect(call.deduct, 3000);
      expect(call.add, 3);
      expect(call.parrotsToCrackers, isFalse);
    });

    testWidgets('방향을 바꾸면 적어 둔 수량을 비운다', (tester) async {
      await open(tester);
      await enter(tester, '2');
      await toCrackersToParrots(tester);

      // 패롯 2개로 적은 수가 크래커 2개로 넘어가면 안 된다.
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
          isEmpty);
      expect(enabled(tester), isFalse);
    });
  });

  group('바꿀 수 없는 수량이면 나가지 않는다', () {
    testWidgets('아무것도 안 적었을 때', (tester) async {
      await open(tester);
      expect(enabled(tester), isFalse);
      await press(tester);
      expect(wallet.calls, isEmpty);
    });

    testWidgets('가진 패롯보다 많을 때', (tester) async {
      await open(tester);
      await enter(tester, '5');
      expect(enabled(tester), isFalse);
      await press(tester);
      expect(wallet.calls, isEmpty);
      expect(find.byType(ExchangeScreen), findsOneWidget);
    });

    testWidgets('크래커가 1,000개 단위가 아닐 때', (tester) async {
      await open(tester);
      await toCrackersToParrots(tester);
      await enter(tester, '1500');
      expect(enabled(tester), isFalse);
      await press(tester);
      expect(wallet.calls, isEmpty);
    });

    testWidgets('가진 만큼 딱 맞으면 나간다', (tester) async {
      await open(tester);
      await enter(tester, '4');
      expect(enabled(tester), isTrue);
      await press(tester);
      expect(wallet.calls.single.deduct, 4);
    });
  });

  group('끝난 뒤', () {
    testWidgets('바꿨으면 알리고 화면을 닫는다', (tester) async {
      await open(tester);
      await enter(tester, '2');
      await press(tester);
      await tester.pumpAndSettle(const Duration(milliseconds: 100),
          EnginePhase.sendSemanticsUpdate, const Duration(seconds: 2));

      expect(find.text('환전했어요.'), findsOneWidget);
      expect(find.byType(ExchangeScreen), findsNothing);
      expect(find.text('더보기'), findsOneWidget);
    });

    testWidgets('못 바꿨으면 까닭을 알리고 화면과 적은 수량을 그대로 둔다', (tester) async {
      wallet.failure = Exception('deadline exceeded at /exchange');
      await open(tester);
      await enter(tester, '2');
      await press(tester);

      expect(find.text(exchangeFailedMessage), findsOneWidget);
      expect(find.textContaining('deadline'), findsNothing);
      expect(find.text('환전했어요.'), findsNothing);
      expect(find.byType(ExchangeScreen), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text,
          '2');
      // 도는 표시가 걷히고 다시 누를 수 있다.
      expect(button(), findsOneWidget);
      expect(enabled(tester), isTrue);
    });

    testWidgets('서버가 우리말로 준 까닭은 그대로 보여준다', (tester) async {
      wallet.failure = StateError('패롯이 모자라요.');
      await open(tester);
      await enter(tester, '2');
      await press(tester);

      expect(find.text('패롯이 모자라요.'), findsOneWidget);
      expect(find.text(exchangeFailedMessage), findsNothing);
    });
  });

  group('두 번 바뀌지 않게', () {
    testWidgets('실패한 환전을 다시 누르면 같은 요청 id로 간다', (tester) async {
      wallet.failure = Exception('timeout');
      await open(tester);
      await enter(tester, '2');
      await press(tester);
      await press(tester);

      expect(wallet.calls, hasLength(2));
      // 서버는 이 id로 같은 환전인지 가린다. 달라지면 두 번 바뀐다.
      expect(wallet.calls[1].id, wallet.calls[0].id);
    });

    testWidgets('수량을 고쳐 누르면 다른 요청 id로 간다', (tester) async {
      wallet.failure = Exception('timeout');
      await open(tester);
      await enter(tester, '2');
      await press(tester);
      await enter(tester, '3');
      await press(tester);

      expect(wallet.calls, hasLength(2));
      expect(wallet.calls[1].deduct, 3);
      expect(wallet.calls[1].id, isNot(wallet.calls[0].id));
    });

    testWidgets('도는 동안에는 한 번 더 눌러도 나가지 않는다', (tester) async {
      wallet.gate = Completer<void>();
      await open(tester);
      await enter(tester, '2');
      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      expect(enabled(tester), isFalse);
      expect(button(), findsNothing, reason: '도는 표시로 바뀐다');
      expect(
          find.descendant(
              of: find.byType(ElevatedButton),
              matching: find.byType(CircularProgressIndicator)),
          findsOneWidget);

      await tester.tap(find.byType(ElevatedButton), warnIfMissed: false);
      await tester.pump();
      expect(wallet.calls, hasLength(1));

      wallet.gate!.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
    });
  });

  // 도는 사이에 뒤로 나가도 환전은 끝난다. 그때 닫힌 화면을 건드리면 터지고,
  // 그 터진 것이 실패로 잡혀 '환전하지 못했어요'가 뜬다 - 실제로는 바뀌었는데.
  testWidgets('도는 사이에 화면을 닫아도 실패했다고 알리지 않는다', (tester) async {
    wallet.gate = Completer<void>();
    await open(tester);
    await enter(tester, '2');
    await tester.tap(find.byType(ElevatedButton));
    await tester.pump();

    tester.state<NavigatorState>(find.byType(Navigator)).pop();
    await tester.pumpAndSettle();
    expect(find.byType(ExchangeScreen), findsNothing);

    wallet.gate!.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(tester.takeException(), isNull);
    expect(find.text(exchangeFailedMessage), findsNothing);
    expect(wallet.calls, hasLength(1));
  });
}
