// 저장 용량 시트의 임시 파일 크기를 함께 쓰는 값에서 따라가기와 Drive 해제
// 단추(정리 잡 반복 530).
//
// 카드 숫자는 `storage_sheet_drive_card_test`가 본다. 남은 것:
// - 임시 파일 크기는 CacheService가 들고 있는 값을 쓴다. 다른 곳(더보기의
//   '임시 파일' 칸, 비우기)이 그 값을 바꾸면 시트도 바로 따라간다(5차 565:
//   각자 재던 때는 한 화면에 '34 MB'와 '38 MB'가 같이 보였다)
// - 시트가 닫힌 뒤 값이 바뀌어도 넘어지지 않는다(듣기를 놓는다)
// - Drive 해제 단추는 묻는 창을 띄운다(해제 뒤 일은 drive_disconnect 쪽 테스트가 본다)
//
// 실행: flutter test test/features/settings/storage_sheet_cache_live_test.dart
import 'dart:async';

import 'package:drift/native.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/infrastructure/services/cache_service.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/shared/utils/format_bytes.dart';
import 'package:parrokit/core/state/provider/clip_provider.dart';
import 'package:parrokit/data/local/app_database.dart';
import 'package:parrokit/features/collection/shared/drive_disconnect.dart';
import 'package:parrokit/features/settings/more/presentation/sections/remote_storage_section.dart';
import 'package:parrokit/features/settings/subscription/presentation/paywall_presenter.dart';
import 'package:parrokit/features/settings/subscription/presentation/providers/subscription_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Paywall implements PaywallPresenter {
  @override
  Future<void> show(BuildContext context) async {}
}

const _mb = 1024 * 1024;

void main() {
  late AppDatabase db;
  late ClipProvider clips;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    clips = ClipProvider(db);
    CacheService.instance.sizeBytes.value = null;
  });

  tearDown(() async {
    CacheService.instance.sizeBytes.value = null;
    clips.dispose();
    await db.close();
  });

  Future<void> open(WidgetTester tester, {int read = 3 * _mb}) async {
    final subscription =
        SubscriptionProvider(firestore: FakeFirebaseFirestore());
    addTearDown(subscription.dispose);
    tester.view.physicalSize = const Size(440, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<ClipProvider>.value(value: clips),
        ChangeNotifierProvider<SubscriptionProvider>.value(value: subscription),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: RemoteStorageDetails(
                presenter: _Paywall(), readCacheBytes: () async => read),
          ),
        ),
      ),
    ));
    await tester.pump();
    await tester.pump();
  }

  String cacheLabel(int bytes) => '임시 파일 ${formatBytes(bytes)}';

  testWidgets('함께 쓰는 임시 파일 크기가 바뀌면 시트도 바로 따라간다', (tester) async {
    await open(tester);
    expect(find.text(cacheLabel(3 * _mb)), findsOneWidget);

    CacheService.instance.sizeBytes.value = 7 * _mb;
    await tester.pump();
    expect(find.text(cacheLabel(7 * _mb)), findsOneWidget);
    expect(find.text(cacheLabel(3 * _mb)), findsNothing);
  });

  testWidgets('열 때 이미 잰 값이 있으면 그것부터 보인다', (tester) async {
    CacheService.instance.sizeBytes.value = 5 * _mb;
    final subscription =
        SubscriptionProvider(firestore: FakeFirebaseFirestore());
    addTearDown(subscription.dispose);
    tester.view.physicalSize = const Size(440, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<ClipProvider>.value(value: clips),
        ChangeNotifierProvider<SubscriptionProvider>.value(value: subscription),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: SingleChildScrollView(
            child: RemoteStorageDetails(
                presenter: _Paywall(),
                // 다시 재는 동안(끝나지 않는 읽기) 먼저 보인다.
                readCacheBytes: () => Completer<int>().future),
          ),
        ),
      ),
    ));
    expect(find.text(cacheLabel(5 * _mb)), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('시트가 닫힌 뒤 값이 바뀌어도 넘어지지 않는다', (tester) async {
    await open(tester);
    await tester.pumpWidget(const SizedBox());
    CacheService.instance.sizeBytes.value = 9 * _mb;
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Drive 해제 단추는 묻는 창을 띄우고, 취소하면 닫힌다', (tester) async {
    clips
      ..hasGoogleDriveLinked = true
      ..googleDriveUsedBytes = 0
      ..cloudStorageUsedBytes = 0;
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('disconnect-google-drive')));
    await tester.pumpAndSettle();
    expect(find.text(driveDisconnectTitle), findsOneWidget);
    await tester.tap(find.text(driveDisconnectCancelLabel));
    await tester.pumpAndSettle();

    expect(find.text(driveDisconnectTitle), findsNothing, reason: '취소하면 닫힌다');
  });
}
