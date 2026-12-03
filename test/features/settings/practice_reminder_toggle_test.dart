// 더보기의 '연습 알림' 줄: 켜고 끄기(정리 잡 반복 348).
//
// `practice_reminder_tile.dart`는 241줄 중 2줄만 돌았다. 켜면 휴대폰 알림
// 권한을 묻고, 설정을 기기에 적고, 알림을 예약한다. 깨지면 조용하다 - 권한을
// 거절했는데 '켜짐'으로 적혀 알림이 영영 안 오거나, 껐는데 예약이 남아 계속
// 울린다.
//
// 알림 플러그인은 테스트에 없다. Android 구현을 등록하고 그 채널을 가로채
// 무엇을 불렀는지만 적는다.
//
// 실행: flutter test test/features/settings/practice_reminder_toggle_test.dart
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

  /// 알림 플러그인에 간 부름(차례대로).
  late List<String> plugin;
  late bool permissionGranted;

  setUpAll(AndroidFlutterLocalNotificationsPlugin.registerWith);

  setUp(() {
    plugin = [];
    permissionGranted = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      plugin.add(call.method);
      return switch (call.method) {
        'initialize' => true,
        'requestNotificationsPermission' => permissionGranted,
        _ => null,
      };
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  Future<void> open(WidgetTester tester, {bool enabled = false}) async {
    SharedPreferences.setMockInitialValues({
      if (enabled) PracticeReminder.enabledKey: true,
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

  Future<void> flip(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('practice-reminder-switch')));
    await tester.pumpAndSettle();
  }

  bool switchOn(WidgetTester tester) => tester
      .widget<Switch>(find.byKey(const ValueKey('practice-reminder-switch')))
      .value;

  Future<bool?> savedEnabled() async => (await SharedPreferences.getInstance())
      .getBool(PracticeReminder.enabledKey);

  int count(String method) => plugin.where((m) => m == method).length;

  testWidgets('꺼져 있으면 무엇을 하는 것인지 적고 스위치가 꺼져 있다', (tester) async {
    await open(tester);
    expect(find.text('연습 알림'), findsOneWidget);
    expect(find.text('정한 시각에 따라 말할 문장을 알려 줘요'), findsOneWidget);
    expect(switchOn(tester), isFalse);
    expect(plugin, isEmpty, reason: '보기만 해서는 알림 쪽을 건드리지 않는다');
  });

  group('켜기', () {
    testWidgets('권한을 받으면 켜짐으로 적고, 알림을 예약하고, 언제 울리는지 적는다', (tester) async {
      await open(tester);
      await flip(tester);

      expect(count('requestNotificationsPermission'), 1);
      expect(await savedEnabled(), isTrue);
      expect(count('zonedSchedule'), greaterThan(0));
      // 먼저 깔려 있던 것을 지우고 새로 깐다(겹쳐 울리지 않게).
      expect(
          plugin.indexOf('cancel'), lessThan(plugin.indexOf('zonedSchedule')));
      expect(switchOn(tester), isTrue);

      final settings = await PracticeReminder.load();
      expect(find.text('${settings.whenLabel} ${settings.pick.hint}'),
          findsOneWidget);
      expect(find.text('정한 시각에 따라 말할 문장을 알려 줘요'), findsNothing);
    });

    // 거절했는데 켜짐으로 적으면 알림이 안 오는 까닭을 알 수 없다.
    testWidgets('권한을 거절하면 켜지 않고, 어디서 켜는지 알린다', (tester) async {
      permissionGranted = false;
      await open(tester);
      await flip(tester);

      expect(count('requestNotificationsPermission'), 1);
      expect(await savedEnabled(), isNot(true));
      expect(count('zonedSchedule'), 0);
      expect(switchOn(tester), isFalse);
      expect(find.text('휴대폰 설정에서 패로킷 알림을 켜야 받을 수 있어요.'), findsOneWidget);
    });
  });

  group('끄기', () {
    testWidgets('꺼짐으로 적고, 깔려 있던 알림을 지우고, 새로 깔지 않는다', (tester) async {
      await open(tester, enabled: true);
      await PracticeReminder.saveLines(['적어 둔 문장']);
      expect(switchOn(tester), isTrue);

      await flip(tester);

      expect(await savedEnabled(), isFalse);
      expect(count('cancel'), greaterThan(0));
      expect(count('zonedSchedule'), 0);
      expect(switchOn(tester), isFalse);
      // 끌 때는 권한을 묻지 않는다.
      expect(count('requestNotificationsPermission'), 0);
      // 다음에 켤 때 묵은 문장으로 깔지 않게 적어 둔 문장도 비운다.
      expect(await PracticeReminder.loadLines(), isEmpty);
    });
  });
}
