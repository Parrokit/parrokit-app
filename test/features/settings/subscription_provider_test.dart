// 구독 Provider가 서버 문서를 지켜보는지.

import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/settings/subscription/domain/subscription_tier.dart';
import 'package:parrokit/features/settings/subscription/presentation/providers/subscription_provider.dart';

void main() {
  late FakeFirebaseFirestore db;

  setUp(() => db = FakeFirebaseFirestore());

  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 20));

  test('서버에 적힌 단계를 그대로 쓴다', () async {
    await db.collection('users').doc('uid-1').set({
      'subscription': {'tier': 'pro', 'status': 'active'},
    });
    final provider = SubscriptionProvider(firestore: db);
    addTearDown(provider.dispose);

    provider.syncUser('uid-1');
    await settle();

    expect(provider.tier, SubscriptionTier.pro);
    expect(provider.isSubscribed, isTrue);
  });

  test('서버 값이 바뀌면 따라 바뀐다', () async {
    await db.collection('users').doc('uid-1').set({
      'subscription': {'tier': 'light', 'status': 'active'},
    });
    final provider = SubscriptionProvider(firestore: db);
    addTearDown(provider.dispose);
    provider.syncUser('uid-1');
    await settle();
    expect(provider.tier, SubscriptionTier.light);

    await db.collection('users').doc('uid-1').set({
      'subscription': {'tier': 'free', 'status': 'expired'},
    });
    await settle();
    expect(provider.tier, SubscriptionTier.free);
    expect(provider.isSubscribed, isFalse);
  });

  test('서버에 구독 칸이 없으면 RevenueCat 값을 쓴다', () async {
    await db.collection('users').doc('uid-1').set({'nickname': '춘배'});
    final provider = SubscriptionProvider(firestore: db);
    addTearDown(provider.dispose);

    provider.syncUser('uid-1');
    provider.applyEntitlements({'parrokit_sub_light'});
    await settle();

    expect(provider.tier, SubscriptionTier.light);
  });

  test('로그아웃하면 무료로 돌아간다', () async {
    await db.collection('users').doc('uid-1').set({
      'subscription': {'tier': 'pro', 'status': 'active'},
    });
    final provider = SubscriptionProvider(firestore: db);
    addTearDown(provider.dispose);
    provider.syncUser('uid-1');
    await settle();
    expect(provider.tier, SubscriptionTier.pro);

    provider.syncUser(null);
    await settle();
    expect(provider.tier, SubscriptionTier.free);
  });

  test('다른 사람으로 바뀌면 그 사람 문서를 본다', () async {
    await db.collection('users').doc('uid-1').set({
      'subscription': {'tier': 'pro', 'status': 'active'},
    });
    await db.collection('users').doc('uid-2').set({
      'subscription': {'tier': 'light', 'status': 'active'},
    });
    final provider = SubscriptionProvider(firestore: db);
    addTearDown(provider.dispose);

    provider.syncUser('uid-1');
    await settle();
    provider.syncUser('uid-2');
    await settle();

    expect(provider.tier, SubscriptionTier.light);
  });

  // 돈 낸 사람이 잠긴 꼴을 기록으로 남기는 자리가 사라지지 않게 지킨다
  // (6차 반복 54). 로그는 테스트에서 들여다볼 수 없어 소스 글자를 본다.
  group('잠긴 꼴 기록', () {
    final source = File(
      'lib/features/settings/subscription/presentation/providers/'
      'subscription_provider.dart',
    ).readAsStringSync();

    test('상태가 바뀔 때마다 재 본다', () {
      expect(source.contains('_recordLockedOut();'), isTrue);
      expect(source.contains('subscriptionLockedOut('), isTrue);
    });

    // AppLogger.e만 출시 빌드에서 Crashlytics로 올라간다. .w로 바꾸면
    // 운영자가 다시 알 수 없게 된다.
    test('Crashlytics까지 올라가는 수준으로 적는다', () {
      final body = source.substring(
        source.indexOf('void _recordLockedOut()'),
      );
      expect(body.contains('AppLogger.e('), isTrue);
    });

    // 스냅샷마다 적으면 Crashlytics가 같은 것으로 덮인다.
    test('같은 것을 되풀이해 적지 않는다', () {
      expect(source.contains('_loggedLockedOut'), isTrue);
    });
  });
}
