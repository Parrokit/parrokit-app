// 구독 중 화면의 남은 패롯·서버 백업 막대와 올리기 단추(반복 738).
//
// `==`↔`!=`를 바꿔도 통과한 셋. 있던 `subscription_status_sheet_test`는 글과
// 단추가 '있는지'만 봤다.
// - 막대 값(`monthly == 0`이면 0, 아니면 남은/매달; `quota == 0`이면 0, 아니면
//   쓴/한도) — 뒤집으면 구독 중인데 두 막대가 늘 비어 보인다
// - 올리기 단추(`onUpgrade == null`이면 끔) — 뒤집으면 받은 길이 있는데 꺼지고,
//   길이 없을 땐 켜져서 누르면 넘어진다
//
// 실행: flutter test test/features/settings/subscription_status_meters_test.dart
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/components/typography/app_texts_theme.dart';
import 'package:parrokit/core/state/provider/user_provider.dart';
import 'package:parrokit/data/models/user.dart';
import 'package:parrokit/features/settings/subscription/domain/subscription_quota.dart';
import 'package:parrokit/features/settings/subscription/domain/subscription_tier.dart';
import 'package:parrokit/features/settings/subscription/presentation/providers/subscription_provider.dart';
import 'package:parrokit/features/settings/subscription/presentation/subscription_status_sheet.dart';
import 'package:provider/provider.dart';

class _User extends ChangeNotifier implements UserProvider {
  @override
  AppUser? get currentUser => const AppUser(id: 'uid-1', subParrots: 40);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Future<void> open(WidgetTester tester, {VoidCallback? onUpgrade}) async {
    final quota = serverStorageQuotaBytes(SubscriptionTier.light);
    final db = FakeFirebaseFirestore();
    await db.collection('users').doc('uid-1').set({
      'subscription': {'tier': 'light', 'status': 'active'},
      'storage': {'usedBytes': quota ~/ 4},
    });
    final subscription = SubscriptionProvider(firestore: db);
    addTearDown(subscription.dispose);
    subscription.syncUser('uid-1');
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));

    final cs = ColorScheme.fromSeed(seedColor: Colors.blue);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<SubscriptionProvider>.value(value: subscription),
        ChangeNotifierProvider<UserProvider>(create: (_) => _User()),
      ],
      child: MaterialApp(
        theme: ThemeData(
            colorScheme: cs, textTheme: appTextTheme(cs, isDark: false)),
        home: Scaffold(body: SubscriptionStatusSheet(onUpgrade: onUpgrade)),
      ),
    ));
    await tester.pump();
  }

  double? meter(WidgetTester tester, String key) => tester
      .widget<LinearProgressIndicator>(find.descendant(
          of: find.byKey(ValueKey(key)),
          matching: find.byType(LinearProgressIndicator)))
      .value;

  testWidgets('남은 패롯과 서버 백업 막대가 그만큼 찬다', (tester) async {
    await open(tester);
    final monthly = monthlyParrotsFor(SubscriptionTier.light);
    expect(meter(tester, 'status-parrots'), closeTo(40 / monthly, 0.001));
    expect(meter(tester, 'status-storage'), closeTo(0.25, 0.001));
  });

  testWidgets('올리기 길을 받았으면 단추가 켜지고 누르면 그 길로 간다', (tester) async {
    var upgraded = 0;
    await open(tester, onUpgrade: () => upgraded++);
    await tester.tap(find.byKey(const ValueKey('status-upgrade')));
    await tester.pump();
    expect(upgraded, 1);
  });

  testWidgets('올리기 길이 없으면 단추를 끈다', (tester) async {
    await open(tester);
    expect(
        tester
            .widget<FilledButton>(find.byKey(const ValueKey('status-upgrade')))
            .onPressed,
        isNull);
  });
}
