// 더보기의 지갑 카드(정리 잡 반복 421).
//
// 패롯·크래커 잔액과 광고·충전·환전 단추를 한 카드에 둔다. 테스트로 띄운
// 적이 없었다(74줄 중 1줄). 돈을 보여 주는 자리라 깨지면 조용하다: 구독
// 패롯을 빼고 적으면 '쓸 수 있는 양'보다 적게 보이고, 환전 안내의 비율이
// 환전 화면과 다르면 안내만 틀린다.
//
// 실행: flutter test test/features/settings/wallet_section_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/state/provider/user_provider.dart';
import 'package:parrokit/data/models/user.dart';
import 'package:parrokit/features/settings/more/presentation/exchange_screen.dart';
import 'package:parrokit/features/settings/more/presentation/sections/wallet_section.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _User extends ChangeNotifier implements UserProvider {
  _User(this.currentUser);

  @override
  final AppUser? currentUser;

  @override
  int get coins => currentUser?.spendableParrots ?? 0;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pump(WidgetTester tester, AppUser? user) async {
    tester.view.physicalSize = const Size(440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ChangeNotifierProvider<UserProvider>.value(
      value: _User(user),
      child: MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: Center(child: WalletSection())),
      ),
    ));
    await tester.pump();
  }

  testWidgets('쓸 수 있는 패롯(구독 패롯 포함)과 크래커를 천 단위로 적는다', (tester) async {
    await pump(
        tester,
        const AppUser(
            id: 'u1', parrots: 1200, subParrots: 30, crackers: 44900));

    expect(find.text('1,230'), findsOneWidget);
    expect(find.text('44,900'), findsOneWidget);
    expect(find.text('구독 패롯 30개 포함'), findsOneWidget);
  });

  testWidgets('구독 패롯이 없으면 포함 안내는 없다', (tester) async {
    await pump(tester, const AppUser(id: 'u1', parrots: 7, crackers: 0));

    expect(find.text('7'), findsOneWidget);
    expect(find.byKey(const ValueKey('wallet-sub-parrots')), findsNothing);
  });

  testWidgets('로그인 전이면 둘 다 0이다', (tester) async {
    await pump(tester, null);
    expect(find.text('0'), findsNWidgets(2));
  });

  testWidgets('? 단추는 두 재화와 환전 비율을 알려 준다', (tester) async {
    await pump(tester, const AppUser(id: 'u1'));
    await tester.tap(find.byTooltip('패롯과 크래커'));
    await tester.pumpAndSettle();

    expect(find.text('패롯과 크래커'), findsWidgets);
    final rate = NumberFormat.decimalPattern('ko').format(exchangeRate);
    expect(find.textContaining('1 패롯은 $rate 크래커로 바꿀 수 있어요.'), findsOneWidget);
    // 환전 화면과 같은 비율이다(지금은 1,000).
    expect(find.textContaining('1,000 크래커'), findsOneWidget);

    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('환전을 누르면 환전 화면을 연다', (tester) async {
    await pump(tester, const AppUser(id: 'u1', parrots: 4, crackers: 44900));
    await tester.tap(find.text('환전'));
    await tester.pumpAndSettle();
    expect(find.byType(ExchangeScreen), findsOneWidget);
  });
}
