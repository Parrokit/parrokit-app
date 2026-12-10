// 글의 공감·스크랩 손잡이를 한 곳에서 꺼내는지(6차 반복 97).
//
// 세 화면이 같은 네 줄을 **여섯 벌** 들고 있었다 - 로그인 가드, 안내 토스트,
// `provider.toggleX(postId, uid)`.
//
// 그 가드가 왜 중요한지는 질문 화면 주석에 적혀 있었다: 빈 uid로 부르면
// `users//likes` 경로가 되어 **예외가 났다**(5차). 지금은 셋 다 막고 있지만,
// 네 번째 화면이 생기면 또 잊을 자리다.
//
// 실행: flutter test test/features/community/post_action_taps_test.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/utils/show_toast.dart';
import 'package:parrokit/core/state/provider/user_provider.dart';
import 'package:parrokit/data/models/user.dart';
import 'package:parrokit/features/community/shared/presentation/community_error_text.dart';
import 'package:parrokit/features/community/shared/presentation/widgets/post_action_taps.dart';
import 'package:provider/provider.dart';

class _Users extends ChangeNotifier implements UserProvider {
  _Users(this.currentUser);
  @override
  final AppUser? currentUser;
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  String squish(String path) =>
      File(path).readAsStringSync().replaceAll(RegExp(r'\s+'), ' ');

  const screens = [
    'lib/features/community/board/presentation/board_view_screen.dart',
    'lib/features/community/vote/presentation/vote_view_screen.dart',
    'lib/features/community/question/presentation/question_view_screen.dart',
  ];

  const taps =
      'lib/features/community/shared/presentation/widgets/post_action_taps.dart';

  test('공용 손잡이가 로그인 가드를 한 번만 둔다', () {
    final s = squish(taps);
    expect(s, contains('showToast(communityLoginRequiredText)'));
    // 가드가 provider를 부르기 **전**이어야 한다.
    expect(s.indexOf('communityLoginRequiredText'),
        lessThan(s.indexOf('toggleLike(postId, uid)')));
    expect(s, contains('toggleLike(postId, uid)'));
    expect(s, contains('toggleScrap(postId, uid)'));
  });

  test('셋 다 공용 손잡이를 쓴다', () {
    for (final path in screens) {
      final s = squish(path);
      expect(s, contains('togglePostLike(context,'), reason: path);
      expect(s, contains('togglePostScrap(context,'), reason: path);
    }
  });

  // 화면에 가드를 다시 적으면 한 곳만 고쳐도 다른 곳이 남는다.
  test('화면이 글 공감·스크랩을 직접 부르지 않는다', () {
    for (final path in screens) {
      final s = squish(path);
      expect(s, isNot(contains('.toggleLike(widget.')), reason: path);
      expect(s, isNot(contains('.toggleScrap(widget.')), reason: path);
      expect(s, isNot(contains('.toggleLike(question.id')), reason: path);
      expect(s, isNot(contains('.toggleScrap(question.id')), reason: path);
      expect(s, isNot(contains('.toggleLike(voteItem.id')), reason: path);
      expect(s, isNot(contains('.toggleScrap(voteItem.id')), reason: path);
    }
  });

  // 반복 80의 고침이 이 watch에 매달려 있다. 반복 97에 하마터면 지웠다 -
  // 손잡이를 빼면서 그 지역 변수가 안 쓰이게 됐기 때문이다.
  test('투표 화면의 build가 사람 바뀜을 여전히 듣는다', () {
    final s = squish(screens[1]);
    // **build 안만 본다.** 파일 전체에서 찾으면 `_buildStickyReplyBar`의
    // 같은 글이 걸려, build의 watch를 지워도 통과한다(일부러 지워 보고 알았다.
    // 원본을 읽는 테스트의 범위 문제를 또 겪었다).
    final at = s.indexOf('Widget build(BuildContext context) {');
    expect(at, greaterThan(0));
    final end = s.indexOf('List<Widget> _buildStructuredComments(', at);
    expect(end, greaterThan(at));
    expect(s.substring(at, end), contains('context.watch<UserProvider>()'),
        reason: '이 watch를 지우면 댓글 줄이 옛 이름·사진으로 남는다(반복 80)');
  });

  // 댓글 보내기 셋과 투표 고르기도 같은 가드를 쓴다(정리 잡 반복 311).
  group('로그인한 사람 꺼내기(반복 311)', () {
    Future<AppUser?> run(WidgetTester tester, AppUser? user) async {
      AppUser? got;
      await tester.pumpWidget(ChangeNotifierProvider<UserProvider>.value(
        value: _Users(user),
        child: MaterialApp(
          scaffoldMessengerKey: scaffoldMessengerKey,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => got = signedInUserOrNotify(context),
                child: const Text('누르기'),
              ),
            ),
          ),
        ),
      ));
      await tester.tap(find.text('누르기'));
      await tester.pump();
      return got;
    }

    testWidgets('로그인 안 했으면 안내하고 null', (tester) async {
      expect(await run(tester, null), isNull);
      expect(find.text(communityLoginRequiredText), findsOneWidget);
    });

    testWidgets('로그인했으면 그 사람, 안내 없음', (tester) async {
      const me = AppUser(id: 'u1', displayName: '앵무');
      expect(await run(tester, me), me);
      expect(find.byType(SnackBar), findsNothing);
    });

    test('글 화면이 가드를 손으로 다시 적지 않는다', () {
      // 댓글 보내기의 가드는 CommentSubmit 한 곳으로 갔다(정리 잡 반복 363).
      // 투표 보기에는 투표 고르기와 댓글 좋아요(2026-12-03부터 알린다) 둘이다.
      const uses = {
        'lib/features/community/vote/presentation/vote_view_screen.dart': 2,
        'lib/features/community/board/presentation/board_view_screen.dart': 0,
        'lib/features/community/question/presentation/question_view_screen.dart':
            0,
        'lib/features/community/shared/presentation/comment_submit.dart': 1,
      };
      uses.forEach((path, n) {
        final s = squish(path);
        expect('signedInUserOrNotify(context)'.allMatches(s).length, n,
            reason: path);
        expect(
            s,
            isNot(contains(
                'if (user == null) { showToast(communityLoginRequiredText); return; }')),
            reason: path);
        expect(
            s,
            isNot(contains(
                'if (currentUser == null) { showToast(communityLoginRequiredText); return; }')),
            reason: path);
      });
    });
  });
}
