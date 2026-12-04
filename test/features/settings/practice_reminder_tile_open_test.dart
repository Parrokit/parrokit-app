// 연습 알림 줄을 눌러 설정 창을 열고, 닫으면 다시 읽는다(정리 잡 반복 545).
//
// 켜고 끄기는 `practice_reminder_toggle_test`가, 창 안은
// `practice_reminder_sheet_test`가 본다. 남은 것: 줄을 누르면 설정 창이
// 뜨고, 창에서 시각을 바꾸고 닫으면 줄의 안내도 새 시각으로 바뀐다. 다시
// 읽지 않으면 줄에 옛 시각이 남는다.
//
// 실행: flutter test test/features/settings/practice_reminder_tile_open_test.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/practice_reminder.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/shared/utils/show_toast.dart';
import 'package:parrokit/core/state/provider/user_provider.dart';
import 'package:parrokit/data/models/user.dart';
import 'package:parrokit/features/settings/more/presentation/widgets/practice_reminder_tile.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _User extends ChangeNotifier implements UserProvider {
  @override
  AppUser? get currentUser => const AppUser(id: 'me');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('dexterous.com/flutter/local_notifications');

  setUpAll(AndroidFlutterLocalNotificationsPlugin.registerWith);
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      return switch (call.method) {
        'initialize' => true,
        'requestNotificationsPermission' => true,
        _ => null,
      };
    });
  });
  tearDown(() => TestDefaultBinaryMessengerBinding
      .instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, null));

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(440, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({
      PracticeReminder.enabledKey: true,
      PracticeReminder.hourKey: 8,
      PracticeReminder.minuteKey: 0,
    });
    await tester.pumpWidget(ChangeNotifierProvider<UserProvider>.value(
      value: _User(),
      child: MaterialApp(
        theme: AppTheme.light,
        scaffoldMessengerKey: scaffoldMessengerKey,
        home: const Scaffold(body: PracticeReminderTile()),
      ),
    ));
    await tester.pumpAndSettle();
  }

  Future<String> whenLabel(WidgetTester tester) async =>
      (await tester.runAsync(PracticeReminder.load))!.whenLabel;

  testWidgets('줄을 누르면 설정 창이 뜨고, 닫으면 바뀐 시각으로 다시 읽는다', (tester) async {
    await open(tester);
    final before = await whenLabel(tester);
    expect(find.textContaining(before), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('practice-reminder-tile')));
    await tester.pumpAndSettle();
    expect(find.byType(PracticeReminderSheet), findsOneWidget);

    // 창에서 시각을 바꾼 꼴: 저장된 시각을 바꿔 둔다.
    await tester.runAsync(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(PracticeReminder.hourKey, 21);
      await prefs.setInt(PracticeReminder.minuteKey, 30);
    });
    final after = await whenLabel(tester);
    expect(after, isNot(before));

    Navigator.of(tester.element(find.byType(PracticeReminderSheet))).pop();
    await tester.pumpAndSettle();
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump();

    expect(find.byType(PracticeReminderSheet), findsNothing);
    expect(find.textContaining(after), findsOneWidget);
    expect(find.textContaining(before), findsNothing);
  });
}
