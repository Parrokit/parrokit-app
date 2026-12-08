// 저장 용량 시트의 서버 칸: 구독 중이면 '쓴 양 / 한도'와 그만큼 찬 막대(반복 720).
//
// `serverTotal == 0`(무료)인지로 갈리는 두 자리를 `!=`로 바꿔도 통과했다.
// 기존 테스트는 구독 중일 때 막대가 '있는지'만 보고 값과 글은 안 봤다.
// - 막대 값 — 뒤집으면 구독 중인데 늘 0으로 비어 보인다
// - 쓴 양 글 — 뒤집으면 구독 중인데 한도 없이 쓴 양만 적는다
//
// 실행: flutter test test/features/settings/storage_server_usage_test.dart
import 'package:drift/native.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/components/typography/app_texts_theme.dart';
import 'package:parrokit/core/shared/utils/format_bytes.dart';
import 'package:parrokit/core/state/provider/clip_provider.dart';
import 'package:parrokit/data/local/app_database.dart';
import 'package:parrokit/features/settings/more/presentation/sections/remote_storage_section.dart';
import 'package:parrokit/features/settings/subscription/domain/subscription_quota.dart';
import 'package:parrokit/features/settings/subscription/domain/subscription_tier.dart';
import 'package:parrokit/features/settings/subscription/presentation/paywall_presenter.dart';
import 'package:parrokit/features/settings/subscription/presentation/providers/subscription_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Paywall implements PaywallPresenter {
  @override
  Future<void> show(BuildContext context) async {}
}

void main() {
  late AppDatabase db;
  late ClipProvider clipProvider;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    clipProvider = ClipProvider(db);
  });

  tearDown(() async {
    clipProvider.dispose();
    await db.close();
  });

  testWidgets('구독 중이면 쓴 양 / 한도를 적고 막대를 그만큼 채운다', (tester) async {
    final total = serverStorageQuotaBytes(SubscriptionTier.light);
    final used = total ~/ 4;
    final store = FakeFirebaseFirestore();
    await store.collection('users').doc('uid-1').set({
      'subscription': {'tier': 'light', 'status': 'active'},
      'storage': {'usedBytes': used},
    });
    final subscription = SubscriptionProvider(firestore: store);
    addTearDown(subscription.dispose);
    subscription.syncUser('uid-1');
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));

    final cs = ColorScheme.fromSeed(seedColor: Colors.blue);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<ClipProvider>.value(value: clipProvider),
        ChangeNotifierProvider<SubscriptionProvider>.value(value: subscription),
      ],
      child: MaterialApp(
        theme: ThemeData(
            colorScheme: cs, textTheme: appTextTheme(cs, isDark: false)),
        home: Scaffold(
          body: RemoteStorageDetails(
            presenter: _Paywall(),
            readCacheBytes: () async => 0,
          ),
        ),
      ),
    ));
    await tester.pump();
    await tester.pump();

    expect(find.text('${formatBytes(used)} / ${formatBytes(total)}'),
        findsOneWidget);
    final bar = tester
        .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));
    expect(bar.value, closeTo(0.25, 0.001));
  });
}
