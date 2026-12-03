// 구독하면 서버 저장이 열린다(5차 457).
//
// 구독 화면은 '서버 백업 5GB·30GB'를 혜택으로 내거는데, 보관함의 서버
// 잠금은 티어를 보지 않았다. 그래서 구독해도 서버에 둔 클립을 불러오지도
// 못했다. 실제로 한도를 막는 것은 서버이고 앱은 보여 줄지만 정한다.

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/constants/clip_storage_constants.dart';
import 'package:parrokit/core/shared/utils/operator_access.dart';
import 'package:parrokit/features/settings/subscription/presentation/providers/subscription_provider.dart';

Future<SubscriptionProvider> _provider({required String tier}) async {
  final store = FakeFirebaseFirestore();
  await store.collection('users').doc('uid-1').set({
    'subscription': {'tier': tier, 'status': 'active'},
  });
  final provider = SubscriptionProvider(firestore: store);
  addTearDown(provider.dispose);
  provider.syncUser('uid-1');
  await Future<void>.delayed(const Duration(milliseconds: 40));
  return provider;
}

void main() {
  // 로그인한 사람은 기본으로 '보통 사람'이다. 갈래마다 바꿔 끼운다(반복 415).
  setUp(() {
    ClipStorageConstants.isSubscriber = false;
    ClipStorageConstants.currentUid = () => 'someone';
  });
  tearDown(() => ClipStorageConstants.isSubscriber = false);

  test('구독 전에는 잠겨 있다', () {
    expect(ClipStorageConstants.isSubscriber, isFalse);
    expect(ClipStorageConstants.isServerStorageLocked, isTrue,
        reason: '유료화 전 기본 잠금은 그대로다');
  });

  test('구독하면 잠금이 풀린다', () async {
    await _provider(tier: 'light');

    expect(ClipStorageConstants.isSubscriber, isTrue);
  });

  test('무료로 돌아가면 다시 잠근다', () async {
    await _provider(tier: 'pro');
    expect(ClipStorageConstants.isSubscriber, isTrue);

    await _provider(tier: 'free');
    expect(ClipStorageConstants.isSubscriber, isFalse);
  });

  test('구독 중이면 서버 저장을 잠그지 않는다', () {
    ClipStorageConstants.isSubscriber = true;

    expect(ClipStorageConstants.isServerStorageLockedForCurrentUser(), isFalse);
  });

  // 유료화 전 잠금은 운영자만 연다. 구독하지 않은 보통 사람·로그아웃은 잠긴다.
  group('구독하지 않았으면 운영자만 연다', () {
    test('보통 사람은 잠긴다', () {
      expect(ClipStorageConstants.isServerStorageLockedForCurrentUser(), isTrue);
    });

    test('로그아웃이면 잠긴다', () {
      ClipStorageConstants.currentUid = () => null;
      expect(ClipStorageConstants.isServerStorageLockedForCurrentUser(), isTrue);
    });

    test('운영자는 열린다', () {
      for (final uid in operatorUids) {
        ClipStorageConstants.currentUid = () => uid;
        expect(ClipStorageConstants.isServerStorageLockedForCurrentUser(),
            isFalse,
            reason: uid);
      }
    });
  });

  test('구독 중이면 누구인지 묻지 않는다', () {
    var asked = 0;
    ClipStorageConstants.currentUid = () {
      asked++;
      return 'someone';
    };
    ClipStorageConstants.isSubscriber = true;
    expect(ClipStorageConstants.isServerStorageLockedForCurrentUser(), isFalse);
    expect(asked, 0);
  });
}
