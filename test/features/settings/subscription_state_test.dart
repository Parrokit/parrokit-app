// 지금 구독이 어떤 상태인지 정하는 규칙. 서버가 먼저고, 없으면 RevenueCat,
// 그것도 없으면 무료다.

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/settings/subscription/domain/subscription_state.dart';
import 'package:parrokit/features/settings/subscription/domain/subscription_tier.dart';

void main() {
  group('서버 값 읽기', () {
    test('단계와 상태, 기간 끝을 읽는다', () {
      final state = subscriptionFromServer({
        'tier': 'pro',
        'status': 'active',
        'periodEnd': 1764000000000,
      });
      expect(state.tier, SubscriptionTier.pro);
      expect(state.status, SubscriptionStatus.active);
      expect(
          state.periodEnd, DateTime.fromMillisecondsSinceEpoch(1764000000000));
      expect(state.isActive, isTrue);
    });

    test('해지 예약과 결제 밀림도 아직 쓸 수 있다', () {
      for (final status in ['canceled', 'grace']) {
        final state =
            subscriptionFromServer({'tier': 'light', 'status': status});
        expect(state.isActive, isTrue, reason: status);
      }
    });

    test('끝났으면 쓸 수 없다', () {
      final state =
          subscriptionFromServer({'tier': 'light', 'status': 'expired'});
      expect(state.isActive, isFalse);
    });

    test('무료면 상태도 끝난 것으로 둔다', () {
      final state =
          subscriptionFromServer({'tier': 'free', 'status': 'active'});
      expect(state.tier, SubscriptionTier.free);
      expect(state.status, SubscriptionStatus.expired);
      expect(state.isActive, isFalse);
    });

    test('값이 없거나 모르는 말이면 무료', () {
      expect(subscriptionFromServer(null).tier, SubscriptionTier.free);
      expect(subscriptionFromServer({'tier': 'platinum'}).tier,
          SubscriptionTier.free);
      expect(subscriptionFromServer({}).periodEnd, isNull);
    });
  });

  group('RevenueCat 값 읽기', () {
    test('프로가 라이트보다 앞선다', () {
      final state =
          subscriptionFromEntitlements({lightEntitlementId, proEntitlementId});
      expect(state.tier, SubscriptionTier.pro);
    });

    test('구독 entitlement가 없으면 무료', () {
      expect(subscriptionFromEntitlements({'parrokit_ads_removed'}).tier,
          SubscriptionTier.free);
      expect(
          subscriptionFromEntitlements(<String>{}).tier, SubscriptionTier.free);
    });
  });

  group('무엇을 믿을지', () {
    const server = SubscriptionState(
        tier: SubscriptionTier.light, status: SubscriptionStatus.active);
    const rc = SubscriptionState(
        tier: SubscriptionTier.pro, status: SubscriptionStatus.active);

    test('서버 값이 있으면 서버를 따른다', () {
      final state =
          resolveSubscription(server: server, revenueCat: rc, fakeTier: '');
      expect(state.tier, SubscriptionTier.light);
    });

    test('서버가 무료라고 해도 그대로 따른다', () {
      final state = resolveSubscription(
          server: SubscriptionState.free, revenueCat: rc, fakeTier: '');
      expect(state.tier, SubscriptionTier.free);
    });

    test('서버 값이 아직 없으면 RevenueCat을 본다', () {
      final state = resolveSubscription(revenueCat: rc, fakeTier: '');
      expect(state.tier, SubscriptionTier.pro);
    });

    test('둘 다 없으면 무료', () {
      expect(resolveSubscription(fakeTier: '').tier, SubscriptionTier.free);
    });

    test('개발 빌드의 가짜 단계가 가장 앞선다', () {
      final state =
          resolveSubscription(server: server, revenueCat: rc, fakeTier: 'free');
      expect(state.tier, SubscriptionTier.free);
      expect(resolveSubscription(server: server, fakeTier: 'pro').tier,
          SubscriptionTier.pro);
    });
  });

  // 돈을 낸 사람이 잠긴 꼴을 알아보는지(6차 반복 54).
  //
  // EXPIRATION 웹훅으로 서버가 expired를 적은 뒤 다시 구독한 웹훅을 놓치면,
  // resolveSubscription이 서버를 먼저 보므로 앱은 무료로 본다. 구매 복원을
  // 눌러도 안 풀린다 - 복원은 RevenueCat 쪽만 고친다. 그 꼴이 생긴 것을
  // 운영자가 알 길이 사용자가 말해 주는 것뿐이었다.
  group('돈 낸 사람이 잠긴 꼴', () {
    const expiredOnServer = SubscriptionState(
      tier: SubscriptionTier.free,
      status: SubscriptionStatus.expired,
    );
    const activeOnStore = SubscriptionState(
      tier: SubscriptionTier.pro,
      status: SubscriptionStatus.active,
    );

    test('서버는 끝났다는데 스토어는 구독 중이면 잠긴 것이다', () {
      expect(
        subscriptionLockedOut(
            server: expiredOnServer, revenueCat: activeOnStore),
        isTrue,
      );
    });

    test('서버 값이 아직 없으면 잠긴 것이 아니다', () {
      // 그때는 resolveSubscription이 RevenueCat을 쓰므로 혜택이 열린다.
      expect(
        subscriptionLockedOut(server: null, revenueCat: activeOnStore),
        isFalse,
      );
    });

    test('스토어도 구독이 없으면 잠긴 것이 아니다', () {
      expect(
        subscriptionLockedOut(server: expiredOnServer, revenueCat: null),
        isFalse,
      );
      expect(
        subscriptionLockedOut(
            server: expiredOnServer, revenueCat: SubscriptionState.free),
        isFalse,
      );
    });

    test('서버가 구독 중이라고 적어 두면 잠긴 것이 아니다', () {
      expect(
        subscriptionLockedOut(server: activeOnStore, revenueCat: activeOnStore),
        isFalse,
      );
    });

    // 해지를 예약했거나 결제가 밀린 것은 기간 안에는 쓸 수 있다. 잠긴 것이 아니다.
    test('서버가 해지 예약·결제 밀림이면 잠긴 것이 아니다', () {
      for (final status in [
        SubscriptionStatus.canceled,
        SubscriptionStatus.grace,
      ]) {
        expect(
          subscriptionLockedOut(
            server:
                SubscriptionState(tier: SubscriptionTier.pro, status: status),
            revenueCat: activeOnStore,
          ),
          isFalse,
          reason: status.name,
        );
      }
    });
  });
}
