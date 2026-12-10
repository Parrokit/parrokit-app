// 구매 복원·구독 관리 열기를 실제로 돌린다(정리 잡 반복 285).
//
// `subscription_actions.dart`(11줄 모두 안 돎)는 소스 글자만 묶여 있었다(`restore_purchases_text_test`).
// RevenueCat 두 채널을 가짜로 두고 돌린다. 틀리면 인터넷이 끊겼는데 '복원할 구독을 찾지 못했어요'라고
// 해서 산 사람이 구독이 없는 줄 안다.
//
// - 복원: 스토어까지 못 가면 '복원하지 못했어요(인터넷 확인)' / 다녀왔는데 켜진 것이 없으면 '찾지
//   못했어요' / 있으면 '복원했어요'
// - 구독 관리: 열리면 말 없음 / 못 열면 '스토어 설정에서 바꿀 수 있어요'
//
// 실행: flutter test test/features/settings/subscription_actions_test.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/utils/show_toast.dart';
import 'package:parrokit/core/state/provider/iap_provider.dart';
import 'package:parrokit/features/settings/subscription/presentation/subscription_actions.dart';
import 'package:parrokit/features/settings/subscription/presentation/subscription_texts.dart';
import 'package:provider/provider.dart';

const _purchases = MethodChannel('purchases_flutter');
const _ui = MethodChannel('purchases_ui_flutter');

Map<String, dynamic> _entitlement(String id) => {
      'identifier': id,
      'isActive': true,
      'willRenew': true,
      'latestPurchaseDate': '2026-12-01T00:00:00Z',
      'originalPurchaseDate': '2026-12-01T00:00:00Z',
      'productIdentifier': 'p.$id',
      'isSandbox': true,
    };

Map<String, dynamic> _info(List<String> active) => {
      'entitlements': {
        'all': {for (final id in active) id: _entitlement(id)},
        'active': {for (final id in active) id: _entitlement(id)},
      },
      'allPurchaseDates': {},
      'activeSubscriptions': [],
      'allPurchasedProductIdentifiers': [],
      'nonSubscriptionTransactions': [],
      'firstSeen': '2026-01-01T00:00:00Z',
      'originalAppUserId': 'u1',
      'allExpirationDates': {},
      'requestDate': '2026-01-01T00:00:00Z',
    };

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  late Object restoreAnswer;
  late bool centerFails;
  late List<String> uiCalls;

  setUp(() {
    restoreAnswer = _info(const []);
    centerFails = false;
    uiCalls = [];
    messenger.setMockMethodCallHandler(_purchases, (call) async {
      final answer = restoreAnswer;
      if (answer is Exception) throw answer;
      return answer;
    });
    messenger.setMockMethodCallHandler(_ui, (call) async {
      uiCalls.add(call.method);
      if (call.method == 'presentCustomerCenter' && centerFails) {
        throw PlatformException(code: 'NO_UI');
      }
      return null;
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(_purchases, null);
    messenger.setMockMethodCallHandler(_ui, null);
  });

  Future<BuildContext> pump(WidgetTester tester, IapProvider iap) async {
    late BuildContext ctx;
    await tester.pumpWidget(ChangeNotifierProvider<IapProvider>.value(
      value: iap,
      child: MaterialApp(
        scaffoldMessengerKey: scaffoldMessengerKey,
        home: Scaffold(body: Builder(builder: (c) {
          ctx = c;
          return const SizedBox();
        })),
      ),
    ));
    return ctx;
  }

  group('복원', () {
    testWidgets('스토어까지 못 가면 인터넷을 확인하라고', (tester) async {
      restoreAnswer = PlatformException(code: 'NETWORK');
      final ctx = await pump(tester, IapProvider());
      await tester.runAsync(() => restorePurchases(ctx));
      await tester.pump();
      expect(find.text(subscriptionRestoreFailedToast), findsOneWidget);
    });

    testWidgets('다녀왔는데 켜진 것이 없으면 찾지 못했다고', (tester) async {
      final ctx = await pump(tester, IapProvider());
      await tester.runAsync(() => restorePurchases(ctx));
      await tester.pump();
      expect(find.text(subscriptionRestoreNoneToast), findsOneWidget);
    });

    testWidgets('켜진 것이 있으면 복원했다고', (tester) async {
      restoreAnswer = _info(const ['parrokit_sub_plus']);
      final iap = IapProvider();
      final ctx = await pump(tester, iap);
      await tester.runAsync(() => restorePurchases(ctx));
      await tester.pump();
      expect(find.text(subscriptionRestoreDoneToast), findsOneWidget);
      expect(iap.activeEntitlements, {'parrokit_sub_plus'});
    });
  });

  group('구독 관리', () {
    testWidgets('열리면 말 없음', (tester) async {
      final ctx = await pump(tester, IapProvider());
      await tester.runAsync(() => openStoreSubscriptions(ctx));
      await tester.pump();
      expect(uiCalls, contains('presentCustomerCenter'));
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('못 열면 스토어 설정에서 바꿀 수 있다고', (tester) async {
      centerFails = true;
      final ctx = await pump(tester, IapProvider());
      await tester.runAsync(() => openStoreSubscriptions(ctx));
      await tester.pump();
      expect(find.textContaining('스토어 설정에서 바꿀 수 있어요'), findsOneWidget);
    });
  });
}
