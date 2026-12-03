// 프로필 편집: 닉네임 중복 확인과 저장(정리 잡 반복 347).
//
// `profile_edit_screen.dart`는 172줄 중 7줄만 돌았다(글과 날수만 보는
// 테스트뿐이었다). 닉네임은 30일에 한 번만 바꿀 수 있어서 잘못 저장되면 한 달을
// 못 고친다. 깨지면 조용하다 - 확인하지 않은 이름이 저장되거나, 이미 있는
// 이름이 통과하거나, 쿨타임 중인데 바뀐다.
//
// 사진 올리기는 저장소(싱글턴)가 얽혀 있어 여기서는 닉네임 길만 본다.
//
// 실행: flutter test test/features/settings/profile_edit_screen_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/shared/utils/action_failed_text.dart';
import 'package:parrokit/core/shared/utils/nickname_rule.dart';
import 'package:parrokit/core/shared/utils/show_toast.dart';
import 'package:parrokit/core/state/provider/user_provider.dart';
import 'package:parrokit/data/models/user.dart';
import 'package:parrokit/features/settings/more/presentation/profile_edit_screen.dart';
import 'package:provider/provider.dart';

class _User extends ChangeNotifier implements UserProvider {
  _User(this.user);

  AppUser? user;
  final calls = <String>[];
  bool available = true;
  bool checkFails = false;

  /// 저장할 때 던질 것. null이면 저장된다.
  Object? saveError;

  @override
  AppUser? get currentUser => user;

  @override
  Future<bool> isNicknameAvailable(String nickname) async {
    calls.add('check $nickname');
    if (checkFails) throw StateError('서버 실패');
    return available;
  }

  @override
  Future<void> updateDisplayName(String? displayName) async {
    calls.add('name $displayName');
    if (saveError != null) throw saveError!;
  }

  @override
  Future<void> updatePhotoUrl(String? photoUrl) async =>
      calls.add('photo $photoUrl');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _User user;

  Future<void> open(WidgetTester tester, {DateTime? lastChangedAt}) async {
    user = _User(AppUser(
      id: 'me',
      displayName: '앵무',
      lastNicknameChangedAt: lastChangedAt,
    ));
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () => context.push('/profile'),
              child: const Text('더보기 화면'),
            ),
          ),
        ),
        GoRoute(
          path: '/profile',
          builder: (_, __) => const ProfileEditScreen(),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(ChangeNotifierProvider<UserProvider>.value(
      value: user,
      child: MaterialApp.router(
        theme: AppTheme.light,
        scaffoldMessengerKey: scaffoldMessengerKey,
        routerConfig: router,
      ),
    ));
    await tester.tap(find.text('더보기 화면'));
    await tester.pumpAndSettle();
  }

  Future<void> type(WidgetTester tester, String name) async {
    await tester.enterText(find.byType(TextField), name);
    await tester.pump();
  }

  Future<void> tapCheck(WidgetTester tester) async {
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
  }

  Future<void> tapDone(WidgetTester tester) async {
    await tester.tap(find.text('완료'));
    await tester.pumpAndSettle();
  }

  bool onProfile() => find.text('프로필 편집').evaluate().isNotEmpty;

  testWidgets('지금 이름을 채워서 열고, 안 바꾸고 완료를 누르면 까닭을 말한다', (tester) async {
    await open(tester);
    expect(find.widgetWithText(TextField, '앵무'), findsOneWidget);
    expect(find.text('확인됨'), findsOneWidget, reason: '지금 이름은 이미 확인된 것으로 본다');

    await tapDone(tester);
    expect(find.text(noChangesMessage), findsOneWidget);
    expect(user.calls, isEmpty);
    expect(onProfile(), isTrue);
  });

  group('중복 확인', () {
    testWidgets('쓸 수 있으면 알리고 "확인됨"으로 바뀐다', (tester) async {
      await open(tester);
      await type(tester, '새이름');
      expect(find.text('중복 확인'), findsOneWidget);

      await tapCheck(tester);

      expect(user.calls, ['check 새이름']);
      expect(find.text(nicknameAvailableMessage), findsOneWidget);
      expect(find.text('확인됨'), findsOneWidget);
    });

    testWidgets('이미 누가 쓰면 그렇게 알리고 확인된 것으로 치지 않는다', (tester) async {
      await open(tester);
      user.available = false;
      await type(tester, '새이름');
      await tapCheck(tester);

      expect(find.text(nicknameTakenMessage), findsOneWidget);
      expect(find.text('확인됨'), findsNothing);

      await tapDone(tester);
      expect(user.calls, ['check 새이름'], reason: '저장하지 않는다');
      expect(find.text(nicknameCheckNeededMessage), findsOneWidget);
    });

    testWidgets('앞뒤 빈칸은 떼고 묻는다', (tester) async {
      await open(tester);
      await type(tester, '  새이름  ');
      await tapCheck(tester);
      expect(user.calls, ['check 새이름']);
    });

    testWidgets('이름이 비면 서버에 묻지 않고 적으라고 한다', (tester) async {
      await open(tester);
      await type(tester, '   ');
      await tapCheck(tester);
      expect(user.calls, isEmpty);
      expect(find.text(nicknameNeededMessage), findsOneWidget);
    });

    testWidgets('지금 쓰는 이름이면 서버에 묻지 않는다', (tester) async {
      await open(tester);
      await type(tester, '다른이름');
      await type(tester, '앵무');
      await tapCheck(tester);
      expect(user.calls, isEmpty);
      expect(find.text('지금 쓰고 있는 이름이에요.'), findsOneWidget);
    });

    testWidgets('확인하지 못하면 통과시키지 않고 다시 하라고 한다', (tester) async {
      await open(tester);
      user.checkFails = true;
      await type(tester, '새이름');
      await tapCheck(tester);

      expect(find.text('확인하지 못했어요. 다시 시도해 주세요.'), findsOneWidget);
      expect(find.text('확인됨'), findsNothing);
    });
  });

  group('저장', () {
    testWidgets('확인하지 않은 이름은 저장하지 않고 확인부터 하라고 한다', (tester) async {
      await open(tester);
      await type(tester, '새이름');
      await tapDone(tester);

      expect(user.calls, isEmpty);
      expect(find.text(nicknameCheckNeededMessage), findsOneWidget);
      expect(onProfile(), isTrue);
    });

    testWidgets('확인한 이름을 한 번 저장하고, 알리고, 화면을 닫는다', (tester) async {
      await open(tester);
      await type(tester, '새이름');
      await tapCheck(tester);
      await tapDone(tester);

      // 사진은 안 바꿨으니 건드리지 않는다.
      expect(user.calls, ['check 새이름', 'name 새이름']);
      expect(find.text('프로필을 바꿨어요.'), findsOneWidget);
      expect(onProfile(), isFalse);
      expect(find.text('더보기 화면'), findsOneWidget);
    });

    // 확인받은 이름과 저장하는 이름이 달라지면 안 된다.
    testWidgets('확인한 뒤에 글자를 또 바꾸면 다시 확인해야 한다', (tester) async {
      await open(tester);
      await type(tester, '새이름');
      await tapCheck(tester);
      await type(tester, '새이름2');
      expect(find.text('확인됨'), findsNothing);

      await tapDone(tester);
      expect(user.calls, ['check 새이름'], reason: '저장하지 않는다');
      expect(find.text(nicknameCheckNeededMessage), findsOneWidget);
    });

    testWidgets('저장하지 못하면 바꿨다고 하지 않고 화면에 그대로 둔다', (tester) async {
      await open(tester);
      // 서버가 준 영어 원문은 그대로 보여 주지 않는다.
      user.saveError = Exception('PERMISSION_DENIED: write failed');
      await type(tester, '새이름');
      await tapCheck(tester);
      await tapDone(tester);

      expect(find.text('프로필을 바꿨어요.'), findsNothing);
      expect(find.text('프로필을 저장하지 못했어요. 다시 시도해 주세요.'), findsOneWidget);
      expect(find.textContaining('PERMISSION_DENIED'), findsNothing);
      expect(onProfile(), isTrue);
    });

    // 앱이 한국어로 적은 까닭(예: 그사이 다른 기기에서 바꿨다)은 그대로 알린다.
    testWidgets('앱이 적은 까닭이 있으면 그 말로 알린다', (tester) async {
      await open(tester);
      user.saveError = StateError('닉네임을 바꾼 지 30일이 지나지 않았어요.');
      await type(tester, '새이름');
      await tapCheck(tester);
      await tapDone(tester);

      expect(find.text('닉네임을 바꾼 지 30일이 지나지 않았어요.'), findsOneWidget);
      expect(onProfile(), isTrue);
    });
  });

  group('30일에 한 번', () {
    testWidgets('바꾼 지 30일이 안 됐으면 못 바꾸고, 며칠 남았는지 적는다', (tester) async {
      await open(tester,
          lastChangedAt: DateTime.now().subtract(const Duration(days: 5)));

      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
      expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
          isNull);
      expect(find.text(nicknameCooldownNote(25)), findsOneWidget);
    });

    testWidgets('30일이 지났으면 바꿀 수 있다', (tester) async {
      await open(tester,
          lastChangedAt: DateTime.now().subtract(const Duration(days: 31)));

      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);
      expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
          isNotNull);
    });
  });
}
