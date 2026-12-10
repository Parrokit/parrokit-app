// 저장 용량 시트의 'Google Drive (더 쓰지 않아요)' 카드(정리 잡 반복 425).
//
// Drive는 더 쓰지 않지만, 아직 연동이 남아 있는 사람에게는 이 카드가 뜨고
// 여기서 연동을 해제한다(해제하면 클립을 기기로 옮긴다). 이 카드 줄이 전부
// 테스트에 안 닿았다(remote_storage_section 55%). 깨지면 조용하다: 연동이
// 남았는데 해제할 길이 안 보이거나, 숫자가 엉뚱하게 보인다.
//
// 실행: flutter test test/features/settings/storage_sheet_drive_card_test.dart
import 'package:drift/native.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/components/typography/app_texts_theme.dart';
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

const _gb = 1024 * 1024 * 1024;

void main() {
  late AppDatabase db;
  late ClipProvider clips;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    clips = ClipProvider(db);
  });

  tearDown(() async {
    clips.dispose();
    await db.close();
  });

  Future<void> open(WidgetTester tester) async {
    final subscription =
        SubscriptionProvider(firestore: FakeFirebaseFirestore());
    addTearDown(subscription.dispose);
    tester.view.physicalSize = const Size(440, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cs = ColorScheme.fromSeed(seedColor: Colors.blue);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<ClipProvider>.value(value: clips),
        ChangeNotifierProvider<SubscriptionProvider>.value(value: subscription),
      ],
      child: MaterialApp(
        theme: ThemeData(
            colorScheme: cs, textTheme: appTextTheme(cs, isDark: false)),
        home: Scaffold(
          body: SingleChildScrollView(
            child: RemoteStorageDetails(
                presenter: _Paywall(), readCacheBytes: () async => 0),
          ),
        ),
      ),
    ));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('Drive 연동이 없으면 카드도 해제 단추도 없다', (tester) async {
    await open(tester);
    expect(find.text('Google Drive (더 쓰지 않아요)'), findsNothing);
    expect(find.byKey(const ValueKey('disconnect-google-drive')), findsNothing);
  });

  testWidgets('남아 있으면 Parrokit 몫·기타 파일·남은 공간과 해제 단추를 보인다', (tester) async {
    clips
      ..hasGoogleDriveLinked = true
      ..googleDriveUsedBytes = 3 * _gb
      ..cloudStorageUsedBytes = 1 * _gb
      ..cloudStorageQuotaBytes = 15 * _gb;
    await open(tester);

    expect(find.text('Google Drive (더 쓰지 않아요)'), findsOneWidget);
    expect(find.text('Parrokit ${formatBytes(1 * _gb)}'), findsOneWidget);
    expect(find.text('기타 파일 ${formatBytes(2 * _gb)}'), findsOneWidget);
    expect(find.text('남은 공간 ${formatBytes(12 * _gb)}'), findsOneWidget);
    expect(find.textContaining('Drive 전체에서 Parrokit 폴더 몫만'), findsOneWidget);

    final disconnect = tester.widget<TextButton>(
        find.byKey(const ValueKey('disconnect-google-drive')));
    expect(disconnect.onPressed, isNotNull);
    expect(find.text(driveDisconnectConfirmLabel), findsOneWidget);
  });

  testWidgets('Drive 전체 용량을 모르면 남은 공간은 빼고 그 까닭을 적는다', (tester) async {
    clips
      ..hasGoogleDriveLinked = true
      ..googleDriveUsedBytes = 3 * _gb
      ..cloudStorageUsedBytes = 1 * _gb
      ..cloudStorageQuotaBytes = null;
    await open(tester);

    expect(find.textContaining('남은 공간'), findsNothing);
    expect(find.textContaining('Drive 전체 사용량은 못 가져와'), findsOneWidget);
    expect(find.text('기타 파일 ${formatBytes(2 * _gb)}'), findsOneWidget);
  });

  testWidgets('전체 용량이 0으로 오면 모르는 것으로 본다', (tester) async {
    clips
      ..hasGoogleDriveLinked = true
      ..googleDriveUsedBytes = 3 * _gb
      ..cloudStorageUsedBytes = 1 * _gb
      ..cloudStorageQuotaBytes = 0;
    await open(tester);
    expect(find.textContaining('남은 공간'), findsNothing);
    expect(find.textContaining('Drive 전체 사용량은 못 가져와'), findsOneWidget);
  });

  testWidgets('Parrokit 몫이 Drive 사용량보다 크게 잡혀도 기타 파일은 0이다', (tester) async {
    clips
      ..hasGoogleDriveLinked = true
      ..googleDriveUsedBytes = 1 * _gb
      ..cloudStorageUsedBytes = 2 * _gb
      ..cloudStorageQuotaBytes = 15 * _gb;
    await open(tester);
    expect(find.text('기타 파일 ${formatBytes(0)}'), findsOneWidget);
  });
}
