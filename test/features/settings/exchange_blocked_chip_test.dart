// 환전소의 막힌 칩을 누르면(정리 잡 반복 538).
//
// 칩 쌓기·'전부'는 `exchange_screen_test`가 본다. 막힌 칩도 눌리게 둔다
// (5차: 흐린 채 눌러도 아무 일이 없어 왜 안 되는지 몰랐다). 누르면 까닭을
// 말하고 적어 둔 수량은 그대로다. 쌓아 둔 뒤에 막히면 합한 수로 말한다.
//
// 실행: flutter test test/features/settings/exchange_blocked_chip_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/shared/utils/show_toast.dart';
import 'package:parrokit/core/shared/widgets/currency_icon.dart';
import 'package:parrokit/core/state/provider/user_provider.dart';
import 'package:parrokit/data/models/user.dart';
import 'package:parrokit/features/settings/more/presentation/exchange_screen.dart';
import 'package:provider/provider.dart';

class _User extends ChangeNotifier implements UserProvider {
  @override
  AppUser? get currentUser =>
      const AppUser(id: 'u1', parrots: 4, crackers: 44900);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(440, 1100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ChangeNotifierProvider<UserProvider>.value(
      value: _User(),
      child: MaterialApp(
        theme: AppTheme.light,
        scaffoldMessengerKey: scaffoldMessengerKey,
        home: const ExchangeScreen(),
      ),
    ));
    await tester.pump();
  }

  String amount(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).controller!.text;

  Future<void> tapChip(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(ActionChip, label));
    await tester.pump();
  }

  testWidgets('막힌 칩은 흐리지만 눌리고, 누르면 까닭을 말하고 수량은 그대로다', (tester) async {
    await open(tester);
    final opacity = tester.widget<Opacity>(find.ancestor(
        of: find.widgetWithText(ActionChip, '+5'),
        matching: find.byType(Opacity)));
    expect(opacity.opacity, 0.4);

    await tapChip(tester, '+5');
    expect(find.text('패롯이 4개뿐이라 5개는 못 바꿔요.'), findsOneWidget);
    expect(amount(tester), '');
  });

  testWidgets('쌓아 둔 뒤에 막히면 합한 수로 말한다', (tester) async {
    await open(tester);
    await tapChip(tester, '+1');
    await tapChip(tester, '+1');
    await tapChip(tester, '+1');
    expect(amount(tester), '3');
    // 3 + 1 = 4는 되고, 그다음 +1(5)은 막힌다.
    await tapChip(tester, '+1');
    expect(amount(tester), '4');
    await tapChip(tester, '+1');
    expect(find.text('패롯이 4개뿐이라 5개는 못 바꿔요.'), findsOneWidget);
    expect(amount(tester), '4');
  });

  // 반복 713: 아래 둘은 `==`↔`!=`를 바꿔도 통과했다. 미리보기 줄이 문제를
  // 경고로 보이는지와, 잔액 칸의 화폐 그림이다.
  testWidgets('못 바꾸는 수량이면 미리보기 줄이 경고 그림·색으로 바뀐다', (tester) async {
    await open(tester);
    Color? previewColor() => tester
        .widget<Text>(find.byKey(const ValueKey('exchange-preview')))
        .style
        ?.color;
    final error =
        Theme.of(tester.element(find.byType(ExchangeScreen))).colorScheme.error;

    await tester.enterText(find.byType(TextField), '1');
    await tester.pump();
    expect(find.byIcon(Icons.info_outline), findsOneWidget);
    expect(find.byIcon(Icons.error_outline_rounded), findsNothing);
    expect(previewColor(), isNot(error));

    await tester.enterText(find.byType(TextField), '5');
    await tester.pump();
    expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    expect(find.byIcon(Icons.info_outline), findsNothing);
    expect(previewColor(), error);
    // 그림과 바탕도 같은 경고 색을 쓴다.
    expect(tester.widget<Icon>(find.byIcon(Icons.error_outline_rounded)).color,
        error);
    final box = tester.widget<Container>(find
        .ancestor(
            of: find.byKey(const ValueKey('exchange-preview')),
            matching: find.byType(Container))
        .first);
    expect(
        (box.decoration as BoxDecoration).color, error.withValues(alpha: 0.08));
  });

  testWidgets('잔액 칸은 이름에 맞는 화폐 그림을 단다', (tester) async {
    await open(tester);
    Currency iconBeside(String title) => tester
        .widget<CurrencyIcon>(find
            .descendant(
                of: find.ancestor(
                    of: find.text(title), matching: find.byType(Row)),
                matching: find.byType(CurrencyIcon))
            .first)
        .currency;

    expect(iconBeside('패롯'), Currency.parrot);
    expect(iconBeside('크래커'), Currency.cracker);
  });
}
