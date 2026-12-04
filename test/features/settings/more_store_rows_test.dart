// 더보기 '상품' 칸의 구독 줄과 패롯 충전 줄(정리 잡 반복 496).
//
// 둘 다 거의 안 돌았다(구독 20/21줄, 충전 14/15줄). 구독 줄은 지금 단계를
// 적고, 구독 중이면 구독 상태 창을, 아니면 구독 화면을 연다. 가장 높은 단계면
// 올리기 길이 없다. 충전 줄은 쓸 수 있는 패롯(받은 것 + 구독 패롯)을 적고
// 누르면 사는 창을 연다.
//
// 실행: flutter test test/features/settings/more_store_rows_test.dart
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/state/provider/user_provider.dart';
import 'package:parrokit/data/models/user.dart';
import 'package:parrokit/features/settings/more/presentation/sections/parrot_topup_section.dart';
import 'package:parrokit/features/settings/more/presentation/sections/subscription_section.dart';
import 'package:parrokit/features/settings/subscription/presentation/paywall_presenter.dart';
import 'package:parrokit/features/settings/subscription/presentation/providers/subscription_provider.dart';
import 'package:provider/provider.dart';

class _User extends ChangeNotifier implements UserProvider {
  @override
  AppUser? get currentUser =>
      const AppUser(id: 'uid-1', parrots: 1200, subParrots: 34);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Paywall implements PaywallPresenter {
  int shown = 0;
  @override
  Future<void> show(BuildContext context) async => shown++;
}

void main() {
  Future<SubscriptionProvider> subscription(WidgetTester tester,
      {String? tier, String status = 'active'}) async {
    final db = FakeFirebaseFirestore();
    if (tier != null) {
      await db.collection('users').doc('uid-1').set({
        'subscription': {'tier': tier, 'status': status},
      });
    }
    final provider = SubscriptionProvider(firestore: db);
    addTearDown(provider.dispose);
    provider.syncUser('uid-1');
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
    return provider;
  }

  Future<void> pump(WidgetTester tester, Widget child,
      {SubscriptionProvider? sub}) async {
    tester.view.physicalSize = const Size(440, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<UserProvider>.value(value: _User()),
        if (sub != null)
          ChangeNotifierProvider<SubscriptionProvider>.value(value: sub),
      ],
      child: MaterialApp(
          theme: AppTheme.light, home: Scaffold(body: Center(child: child))),
    ));
    await tester.pump();
  }

  String tierName(WidgetTester tester) => tester
      .widget<Text>(find.byKey(const ValueKey('subscription-tier-name')))
      .data!;

  group('구독 줄', () {
    testWidgets('무료면 무료라 적고, 누르면 구독 화면을 연다', (tester) async {
      final paywall = _Paywall();
      await pump(tester, SubscriptionSection(presenter: paywall),
          sub: await subscription(tester));
      expect(tierName(tester), '무료');
      expect(find.text('광고 없이, 매달 패롯을 받아요.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('subscription-row')));
      await tester.pumpAndSettle();
      expect(paywall.shown, 1);
      expect(find.byKey(const ValueKey('status-tier-name')), findsNothing);
    });

    testWidgets('구독 중이면 상태 창을 열고, 거기서 올리기를 누르면 구독 화면', (tester) async {
      final paywall = _Paywall();
      await pump(tester, SubscriptionSection(presenter: paywall),
          sub: await subscription(tester, tier: 'plus'));
      expect(tierName(tester), '플러스');
      expect(find.text('구독 중이에요. 눌러서 관리해요.'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('subscription-row')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('status-tier-name')), findsOneWidget);
      expect(paywall.shown, 0, reason: '구독 중이면 바로 구독 화면으로 가지 않는다');

      await tester.tap(find.byKey(const ValueKey('status-upgrade')));
      await tester.pumpAndSettle();
      expect(paywall.shown, 1);
    });

    testWidgets('가장 높은 단계면 상태 창에 올리기 길이 없다', (tester) async {
      await pump(tester, SubscriptionSection(presenter: _Paywall()),
          sub: await subscription(tester, tier: 'max'));
      await tester.tap(find.byKey(const ValueKey('subscription-row')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('status-tier-name')), findsOneWidget);
      expect(find.byKey(const ValueKey('status-upgrade')), findsNothing);
    });
  });

  group('패롯 충전 줄', () {
    testWidgets('쓸 수 있는 패롯(받은 것 + 구독 패롯)을 자릿수 쉼표로 적고, 누르면 사는 창',
        (tester) async {
      var bought = 0;
      await pump(tester, ParrotTopupSection(onBuy: (_) async => bought++));
      expect(
          tester
              .widget<Text>(find.byKey(const ValueKey('parrot-topup-balance')))
              .data,
          '1,234개');
      expect(find.text(parrotTopupTitle), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('parrot-topup-row')));
      await tester.pump();
      expect(bought, 1);
    });
  });
}
