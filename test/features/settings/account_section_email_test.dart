// 더보기 맨 위 계정 칸의 이메일 인증 안내(정리 잡 반복 414).
//
// 전에는 build가 `FirebaseAuth.instance`를 바로 읽어 이 칸을 테스트로 띄울
// 수 없었다. 인증을 읽는 길만 바꿔 끼울 수 있게 했다(`emailVerified`, 비우면
// 그대로 Firebase에서 읽는다).
//
// 이 칸이 깨지면 조용하다: 인증한 사람에게 '미인증'이 남거나, 미인증인데
// 다시 보내기 단추가 안 보여 막힌다.
//
// 실행: flutter test test/features/settings/account_section_email_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/shared/utils/show_toast.dart';
import 'package:parrokit/core/state/provider/user_provider.dart';
import 'package:parrokit/data/models/user.dart';
import 'package:parrokit/features/settings/more/presentation/sections/account_section.dart';
import 'package:parrokit/features/settings/more/presentation/sections/email_verification_section.dart';
import 'package:provider/provider.dart';

class _User extends ChangeNotifier implements UserProvider {
  _User(this.currentUser);

  @override
  final AppUser? currentUser;

  @override
  bool isLoading = false;

  /// 서버에서 다시 읽었을 때의 인증 여부.
  bool verifiedOnServer = false;
  Object? failWith;
  final calls = <String>[];

  @override
  Future<void> reloadFirebaseUser() async {
    calls.add('reload');
    if (failWith != null) throw failWith!;
  }

  @override
  Future<bool> isEmailVerified() async {
    calls.add('isVerified');
    return verifiedOnServer;
  }

  @override
  Future<void> sendEmailVerification() async {
    calls.add('send');
    if (failWith != null) throw failWith!;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _emailUser = AppUser(id: 'u1', displayName: '앵무', email: 'a@b.c');

void main() {
  Future<_User> pump(WidgetTester tester,
      {AppUser? user = _emailUser, required bool verified}) async {
    final provider = _User(user);
    await tester.pumpWidget(ChangeNotifierProvider<UserProvider>.value(
      value: provider,
      child: MaterialApp(
        theme: AppTheme.light,
        scaffoldMessengerKey: scaffoldMessengerKey,
        home: Scaffold(body: AccountSection(emailVerified: () => verified)),
      ),
    ));
    return provider;
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pump();
    await tester.pump();
  }

  testWidgets('인증 전이면 미인증 표시와 두 단추를 보인다', (tester) async {
    await pump(tester, verified: false);
    expect(find.text('앵무'), findsOneWidget);
    expect(find.text('이메일 미인증'), findsOneWidget);
    expect(find.byType(EmailVerificationSection), findsOneWidget);
    expect(find.text('인증 여부 확인'), findsOneWidget);
    expect(find.text('인증 메일 재전송'), findsOneWidget);
  });

  testWidgets('인증했으면 인증됨만 보이고 단추는 없다', (tester) async {
    await pump(tester, verified: true);
    expect(find.text('이메일 인증됨'), findsOneWidget);
    expect(find.text('이메일 미인증'), findsNothing);
    expect(find.byType(EmailVerificationSection), findsNothing);
  });

  testWidgets('이메일이 없는 계정(소셜 로그인)은 인증 얘기를 안 한다', (tester) async {
    await pump(tester,
        user: const AppUser(id: 'u2', displayName: '카카오'), verified: false);
    expect(find.text('이메일 미인증'), findsNothing);
    expect(find.text('이메일 인증됨'), findsNothing);
    expect(find.byType(EmailVerificationSection), findsNothing);
  });

  group('인증 여부 확인', () {
    testWidgets('다시 읽고 마쳤으면 마쳤다고', (tester) async {
      final user = await pump(tester, verified: false);
      user.verifiedOnServer = true;
      await tapText(tester, '인증 여부 확인');
      expect(user.calls, ['reload', 'isVerified']);
      expect(find.text('이메일 인증을 마쳤어요.'), findsOneWidget);
    });

    testWidgets('아직이면 아직이라고', (tester) async {
      final user = await pump(tester, verified: false);
      await tapText(tester, '인증 여부 확인');
      expect(find.text('아직 이메일 인증 전이에요.'), findsOneWidget);
      expect(user.calls, ['reload', 'isVerified']);
    });

    testWidgets('읽지 못하면 다시 하라고', (tester) async {
      final user = await pump(tester, verified: false);
      user.failWith = Exception('network');
      await tapText(tester, '인증 여부 확인');
      expect(find.text('인증 상태를 확인하지 못했어요. 다시 시도해 주세요.'), findsOneWidget);
    });
  });

  group('인증 메일 재전송', () {
    testWidgets('보내면 스팸함도 보라고', (tester) async {
      final user = await pump(tester, verified: false);
      await tapText(tester, '인증 메일 재전송');
      expect(user.calls, ['send']);
      expect(find.text('인증 메일을 보냈어요. 안 보이면 스팸함도 봐 주세요.'), findsOneWidget);
    });

    testWidgets('못 보내면 다시 하라고', (tester) async {
      final user = await pump(tester, verified: false);
      user.failWith = Exception('network');
      await tapText(tester, '인증 메일 재전송');
      expect(find.text('인증 메일을 보내지 못했어요. 다시 시도해 주세요.'), findsOneWidget);
    });
  });

  testWidgets('처리 중이면 두 단추를 막는다', (tester) async {
    final provider = _User(_emailUser)..isLoading = true;
    await tester.pumpWidget(ChangeNotifierProvider<UserProvider>.value(
      value: provider,
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: AccountSection(emailVerified: () => false)),
      ),
    ));
    for (final label in ['인증 여부 확인', '인증 메일 재전송']) {
      final button = tester
          .widget<OutlinedButton>(find.widgetWithText(OutlinedButton, label));
      expect(button.onPressed, isNull, reason: label);
    }
  });
}
