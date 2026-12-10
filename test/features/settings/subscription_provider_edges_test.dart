// 구독 상태: 서버 문서를 못 읽을 때와 '돈 낸 사람이 잠겼다' 기록(정리 잡 반복 283).
//
// `subscription_provider_test`가 서버 값·바뀜·RevenueCat 대체를 묶었다. 남은 두 갈래:
// - 구독 문서 읽기가 넘어지면 서버 값을 버리고 RevenueCat 값으로 본다(돈 낸 사람이 잠기지 않게)
// - 서버는 '구독 아님'인데 스토어는 구독 중이면 한 번만 기록을 남긴다. 풀렸다가 다시 생기면 또 남긴다
//   (기록은 `AppLogger.e` → 출력으로 잡는다)
//
// 실행: flutter test test/features/settings/subscription_provider_edges_test.dart
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/settings/subscription/domain/subscription_state.dart';
import 'package:parrokit/features/settings/subscription/domain/subscription_tier.dart';
import 'package:parrokit/features/settings/subscription/presentation/providers/subscription_provider.dart';

/// 사람 문서 지켜보기가 곧바로 넘어지는 Firestore.
class _Broken extends Fake implements FirebaseFirestore {
  @override
  CollectionReference<Map<String, dynamic>> collection(String path) => _Col();
}

// 지켜보기가 넘어지는 문서를 만들 길이 가짜 Firestore에 없어 직접 흉내 낸다. 쓰는 메서드는 둘뿐이다.
// ignore: subtype_of_sealed_class
class _Col extends Fake implements CollectionReference<Map<String, dynamic>> {
  @override
  DocumentReference<Map<String, dynamic>> doc([String? path]) => _Doc();
}

// ignore: subtype_of_sealed_class
class _Doc extends Fake implements DocumentReference<Map<String, dynamic>> {
  @override
  Stream<DocumentSnapshot<Map<String, dynamic>>> snapshots(
          {bool includeMetadataChanges = false,
          ListenSource source = ListenSource.defaultSource}) =>
      Stream.error(StateError('permission-denied'));
}

const _lockedOut = '돈 낸 사람이 잠겼다';

void main() {
  Future<void> settle() =>
      Future<void>.delayed(const Duration(milliseconds: 20));

  test('구독 문서를 못 읽으면 RevenueCat 값으로 본다', () async {
    final provider = SubscriptionProvider(firestore: _Broken());
    addTearDown(provider.dispose);
    var notified = 0;
    provider.addListener(() => notified++);
    provider.applyEntitlements({proEntitlementId});
    provider.syncUser('u1');
    await settle();
    expect(provider.tier, SubscriptionTier.pro);
    expect(provider.isSubscribed, isTrue);
    expect(notified, greaterThanOrEqualTo(2));
  });

  test("서버는 아님·스토어는 구독이면 '잠겼다'를 한 번만, 풀렸다 다시 생기면 또", () async {
    final logs = <String>[];
    await runZoned(() async {
      final db = FakeFirebaseFirestore();
      await db.collection('users').doc('u1').set({
        'subscription': {'tier': 'free', 'status': 'expired'},
      });
      final provider = SubscriptionProvider(firestore: db);
      provider.syncUser('u1');
      await settle();
      // 잠기기 전에는 적지 않는다. 갈래가 뒤집히면 여기서 먼저 적고, 그 뒤
      // 셈이 우연히 맞아 아래 두 확인만으로는 잡히지 않았다(정리 잡 반복 771).
      expect(logs.where((l) => l.contains(_lockedOut)), isEmpty);

      provider.applyEntitlements({proEntitlementId}); // 잠김 생김
      provider.applyEntitlements({proEntitlementId}); // 그대로
      expect(logs.where((l) => l.contains(_lockedOut)), hasLength(1));
      // 출시 빌드에서 Crashlytics까지 올라가는 오류 단계로 남긴다.
      expect(logs.firstWhere((l) => l.contains(_lockedOut)),
          startsWith('[ERROR]'));

      provider.applyEntitlements({}); // 풀림
      expect(logs.where((l) => l.contains(_lockedOut)), hasLength(1),
          reason: '풀렸을 때는 새로 적지 않는다');
      provider.applyEntitlements({proEntitlementId}); // 다시 생김
      expect(logs.where((l) => l.contains(_lockedOut)), hasLength(2));
      expect(provider.isSubscribed, isFalse, reason: '서버 값을 먼저 본다(5차 결정)');
      provider.dispose();
    }, zoneSpecification: ZoneSpecification(print: (_, __, ___, line) {
      logs.add(line);
    }));
  });
}
