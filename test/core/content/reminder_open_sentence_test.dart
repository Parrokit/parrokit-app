// 연습 알림을 눌렀을 때 **진짜로** 그 문장 시트를 여는 길(정리 잡 반복 410).
//
// `reminder_tap_test`는 여는 길(`openSentence`)을 가짜로 바꿔 끼워 '불렀다'만
// 본다. 기본 길(`_openSentenceSheet`)은 테스트에서 한 번도 안 돌았다. 이 길은
// 누가 보고 있는지(로그인했으면 그 계정, 아니면 손님 `guest`)로 문장을 찾는다.
// 계정을 잘못 고르면 시트가 **말없이 안 뜬다** - 못 찾으면 아무것도 안 한다.
//
// 실행: flutter test test/core/content/reminder_open_sentence_test.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/app/router/app_router.dart';
import 'package:parrokit/core/content/my_sentence_store.dart';
import 'package:parrokit/core/infrastructure/services/local_notification_service.dart';
import 'package:parrokit/core/state/provider/user_provider.dart';
import 'package:parrokit/data/models/user.dart';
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

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('flutter_tts'), (_) async => 1);
  });

  Future<String> seed(String accountId, String text) async {
    await MySentenceStore.add(accountId, language: '영어', text: text);
    return (await MySentenceStore.load(accountId))
        .firstWhere((s) => s.text == text)
        .id;
  }

  Future<void> pumpApp(WidgetTester tester, {bool signedIn = false}) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = MaterialApp(
      navigatorKey: rootNavigatorKey,
      home: const Scaffold(body: Text('홈')),
    );
    await tester.pumpWidget(signedIn
        ? ChangeNotifierProvider<UserProvider>.value(value: _User(), child: app)
        : app);
  }

  Future<void> tapOpen(WidgetTester tester, String id) async {
    await tester.runAsync(() => LocalNotificationService.openSentence(id));
    await tester.pumpAndSettle();
  }

  testWidgets('로그인 안 했으면 손님 문장에서 찾아 시트를 연다', (tester) async {
    final id = await tester.runAsync(() => seed('guest', 'Guest hello'));
    await pumpApp(tester);

    await tapOpen(tester, id!);

    expect(find.text('Guest hello'), findsWidgets);
  });

  testWidgets('로그인했으면 그 계정 문장에서 찾는다', (tester) async {
    final mine = await tester.runAsync(() => seed('me', 'My hello'));
    final guests = await tester.runAsync(() => seed('guest', 'Guest only'));
    await pumpApp(tester, signedIn: true);

    await tapOpen(tester, mine!);
    expect(find.text('My hello'), findsWidgets);
    Navigator.of(tester.element(find.text('My hello').first)).pop();
    await tester.pumpAndSettle();

    // 손님 몫은 이 계정의 것이 아니다.
    await tapOpen(tester, guests!);
    expect(find.text('Guest only'), findsNothing);
  });

  testWidgets('못 찾으면(지운 문장) 아무것도 안 연다', (tester) async {
    // 다른 문장은 있다. 엉뚱한 것을 열면 안 된다.
    await tester.runAsync(() => seed('guest', 'Another one'));
    await pumpApp(tester);
    await tapOpen(tester, 'no-such-sentence');
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.text('Another one'), findsNothing);
    expect(find.text('홈'), findsOneWidget);
  });
}
