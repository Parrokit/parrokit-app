// 몫을 산 뒤 무엇을 보이는지(정리 잡 반복 537).
//
// 사기 단추·늦은 구매의 id는 `assist_usage_section_test`가 본다. 남은 것은
// 끝난 뒤의 말:
// - 아까 늦게 간 같은 요청이 이미 들어가 있었으면(받은 것 0) 덮개('짜잔')
//   대신 '이미 들어가 있었어요'라고 말한다 - 아무 말 없으면 눌러도 안 된 줄
//   알고 또 누른다
// - 서버가 막으면(패롯 모자람 등) 그 까닭을 그대로 말한다
// - 받았으면 덮개를 띄운다
//
// 실행: flutter test test/features/settings/assist_usage_buy_result_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:parrokit/core/content/example_credits.dart';
import 'package:parrokit/core/content/sentence_assist.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/shared/utils/show_toast.dart';
import 'package:parrokit/features/settings/more/presentation/sections/assist_usage_section.dart';
import 'package:parrokit/features/settings/subscription/domain/subscription_tier.dart';
import 'package:parrokit/core/state/provider/user_provider.dart';
import 'package:parrokit/data/models/user.dart';
import 'package:parrokit/features/settings/subscription/presentation/providers/subscription_provider.dart';

class _FakeAssist implements SentenceAssist {
  _FakeAssist({
    this.remainingToday,
    this.dailyLimit,
    this.examplesRemainingToday,
    this.exampleDailyLimit,
  });

  @override
  int? remainingToday;
  @override
  int? dailyLimit;
  @override
  int? examplesRemainingToday;
  @override
  int? exampleDailyLimit;
  @override
  int? get maxExamplesPerWord => 3;

  @override
  int? exampleCredits;

  @override
  int? assistCredits;

  int refreshCalls = 0;

  @override
  Future<void> refreshUsage() async {
    refreshCalls++;
  }

  @override
  Future<SentenceSuggestion> suggest(
          {required String language, required String text}) async =>
      const SentenceSuggestion();
  @override
  Future<SentenceComplete> complete({
    required String language,
    String text = '',
    String translation = '',
    String pronunciation = '',
    bool word = false,
  }) async =>
      const SentenceComplete();

  @override
  Future<WordSuggestion> suggestWord({
    required String language,
    required String word,
    String meaning = '',
    List<String> existingExamples = const [],
    int count = 1,
  }) async =>
      const WordSuggestion();
}

class _FakeSubscription extends ChangeNotifier implements SubscriptionProvider {
  _FakeSubscription(this._tier);
  final SubscriptionTier _tier;

  @override
  SubscriptionTier get tier => _tier;

  @override
  noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUser extends ChangeNotifier implements UserProvider {
  _FakeUser(this.parrots);
  final int parrots;

  @override
  AppUser? get currentUser => AppUser(id: 'uid-1', parrots: parrots);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// 첫 호출은 늦게 간 척(타임아웃), 두 번째는 받아들인 척 한다.

/// 정해 둔 답을 주는 구매.
class _Credits implements ExampleCreditsService {
  _Credits(this.answer);
  final Object answer;

  @override
  Future<ExampleCreditsResult> buy({
    int packs = 1,
    String? requestId,
    bool assist = false,
  }) async {
    final a = answer;
    if (a is Exception) throw a;
    return a as ExampleCreditsResult;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// 받은 뒤 띄우는 덮개('짜잔', reward_celebration의 비공개 위젯).
final _celebration = find
    .byWidgetPredicate((w) => w.runtimeType.toString() == '_RewardCelebration');

void main() {
  Future<void> buy(WidgetTester tester, Object answer) async {
    tester.view.physicalSize = const Size(600, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      scaffoldMessengerKey: scaffoldMessengerKey,
      home: MultiProvider(
        providers: [
          ChangeNotifierProvider<SubscriptionProvider>.value(
              value: _FakeSubscription(SubscriptionTier.free)),
          ChangeNotifierProvider<UserProvider>.value(value: _FakeUser(10)),
        ],
        child: Scaffold(
          body: AssistUsageSection(
            assist: _FakeAssist(
              dailyLimit: 3,
              remainingToday: 3,
              exampleDailyLimit: 10,
              examplesRemainingToday: 10,
            ),
            credits: _Credits(answer),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('assist-usage-buy')));
    // 덮개는 잠깐 뒤 스스로 닫힌다. 다 흘려보내지 않고 뜬 순간을 본다.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
  }

  testWidgets('이미 들어가 있었으면 덮개 대신 그렇게 말한다', (tester) async {
    await buy(
        tester, const ExampleCreditsResult(credits: 10, bought: 0, spent: 0));
    expect(find.text(exampleCreditAlreadyMessage), findsOneWidget);
    expect(_celebration, findsNothing);
  });

  testWidgets('서버가 막으면 그 까닭을 그대로 말한다', (tester) async {
    await buy(tester, const ExampleCreditsFailed('패롯이 2개 모자라요. 지금 1개 있어요.'));
    expect(find.text('패롯이 2개 모자라요. 지금 1개 있어요.'), findsOneWidget);
    expect(_celebration, findsNothing);
  });

  testWidgets('받았으면 덮개를 띄우고 이미 들어갔다는 말은 없다', (tester) async {
    await buy(
        tester, const ExampleCreditsResult(credits: 20, bought: 10, spent: 3));
    expect(_celebration, findsOneWidget);
    expect(find.text(exampleCreditAlreadyMessage), findsNothing);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });
}
