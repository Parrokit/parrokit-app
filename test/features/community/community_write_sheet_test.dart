// 커뮤니티 '무엇을 올릴까요?' 창의 네 갈래(정리 잡 반복 548).
//
// 창 글귀는 `write_screen_wording_test`·`sheet_title_overlap_test`가 본다.
// 남은 것: 고르면 창을 닫고 그 길로 간다 - 글쓰기·질문하기·투표 만들기는 각
// 쓰기 화면으로, 문장 공유하기는 내 문장 공유 창을 띄운다. 창을 안 닫으면
// 쓰기 화면이 창 아래에 깔린다.
//
// 실행: flutter test test/features/community/community_write_sheet_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:parrokit/core/app/router/app_routes.dart';
import 'package:parrokit/core/state/provider/user_provider.dart';
import 'package:parrokit/data/models/user.dart';
import 'package:parrokit/features/collection/shell/presentation/widgets/share_my_sentence_sheet.dart';
import 'package:parrokit/features/community/shell/presentation/sections/community_shell_write_sheet.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _User extends ChangeNotifier implements UserProvider {
  @override
  AppUser? get currentUser => const AppUser(id: 'me', displayName: '앵무');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(440, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showCommunityWriteBottomSheet(context),
              child: const Text('올리기'),
            ),
          ),
        ),
      ),
      for (final (path, name) in [
        (AppRoutes.communityBoardWritePath, '게시판 쓰기 화면'),
        (AppRoutes.communityQuestionWritePath, '질문 쓰기 화면'),
        (AppRoutes.communityVoteWritePath, '투표 쓰기 화면'),
      ])
        GoRoute(path: path, builder: (_, __) => Scaffold(body: Text(name))),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(ChangeNotifierProvider<UserProvider>.value(
      value: _User(),
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.tap(find.text('올리기'));
    await tester.pumpAndSettle();
    expect(find.text('무엇을 올릴까요?'), findsOneWidget);
  }

  for (final (option, screen) in [
    ('글쓰기', '게시판 쓰기 화면'),
    ('질문하기', '질문 쓰기 화면'),
    ('투표 만들기', '투표 쓰기 화면'),
  ]) {
    testWidgets('$option을 고르면 창을 닫고 $screen으로 간다', (tester) async {
      await open(tester);
      await tester.tap(find.text(option));
      await tester.pumpAndSettle();
      expect(find.text(screen), findsOneWidget);
      expect(find.text('무엇을 올릴까요?', skipOffstage: false), findsNothing,
          reason: '창은 닫힌다(쓰기 화면 아래에 깔리지 않는다)');
    });
  }

  testWidgets('문장 공유하기를 고르면 창을 닫고 내 문장 공유 창을 띄운다', (tester) async {
    await open(tester);
    await tester.tap(find.text('문장 공유하기'));
    await tester.pump();
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pumpAndSettle();
    expect(find.text('무엇을 올릴까요?'), findsNothing);
    final sheet =
        tester.widget<ShareMySentenceSheet>(find.byType(ShareMySentenceSheet));
    expect(sheet.accountId, 'me');
  });
}
