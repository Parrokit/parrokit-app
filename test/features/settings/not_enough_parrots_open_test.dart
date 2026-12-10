// 패롯이 모자랄 때 안내 창을 여는 길(정리 잡 반복 522).
//
// 창의 모양과 단추는 `not_enough_parrots_test`가 본다(창을 바로 그려서).
// 남은 것: 화면을 쥐지 않은 Provider가 부르는 `showNotEnoughParrots`는 앱의
// 맨 위 화면이 있으면 토스트가 아니라 **창**을 띄운다. 창을 여는 함수는
// 숫자와 충전·구독 길을 그대로 넘긴다. 하나라도 빠지면 '충전하기'가 엉뚱한
// 곳(진짜 스토어)을 연다.
//
// 실행: flutter test test/features/settings/not_enough_parrots_open_test.dart
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/app/router/app_router.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/shared/utils/show_toast.dart';
import 'package:parrokit/features/settings/subscription/presentation/not_enough_parrots_sheet.dart';
import 'package:parrokit/features/settings/subscription/presentation/paywall_presenter.dart';
import 'package:parrokit/features/settings/subscription/presentation/providers/subscription_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Paywall implements PaywallPresenter {
  int shown = 0;
  @override
  Future<void> show(BuildContext context) async => shown++;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<BuildContext> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final sub = SubscriptionProvider(firestore: FakeFirebaseFirestore());
    addTearDown(sub.dispose);
    late BuildContext ctx;
    await tester.pumpWidget(ChangeNotifierProvider<SubscriptionProvider>.value(
      value: sub,
      child: MaterialApp(
        theme: AppTheme.light,
        navigatorKey: rootNavigatorKey,
        scaffoldMessengerKey: scaffoldMessengerKey,
        home: Scaffold(body: Builder(builder: (c) {
          ctx = c;
          return const SizedBox();
        })),
      ),
    ));
    return ctx;
  }

  testWidgets('맨 위 화면이 있으면 토스트가 아니라 창을 띄운다', (tester) async {
    await pump(tester);
    showNotEnoughParrots(needed: 6, have: 3);
    await tester.pumpAndSettle();
    expect(find.byType(NotEnoughParrotsSheet), findsOneWidget);
    expect(find.text(notEnoughParrotsBody(needed: 6, have: 3)), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('여는 함수는 충전 길을 넘긴다: 누르면 창을 닫고 그 길로 간다', (tester) async {
    final ctx = await pump(tester);
    var toppedUp = 0;
    showNotEnoughParrotsSheet(ctx,
        needed: 5, have: 4, onTopup: (_) async => toppedUp++);
    await tester.pumpAndSettle();
    final sheet = tester
        .widget<NotEnoughParrotsSheet>(find.byType(NotEnoughParrotsSheet));
    expect((sheet.needed, sheet.have), (5, 4));

    await tester.tap(find.byKey(const ValueKey('not-enough-topup')));
    await tester.pumpAndSettle();
    expect(toppedUp, 1);
    expect(find.byType(NotEnoughParrotsSheet), findsNothing);
  });

  testWidgets('여는 함수는 구독 길도 넘긴다', (tester) async {
    final ctx = await pump(tester);
    final paywall = _Paywall();
    showNotEnoughParrotsSheet(ctx, needed: 5, have: 4, presenter: paywall);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('not-enough-subscribe')));
    await tester.pumpAndSettle();
    expect(paywall.shown, 1);
  });
}
