// 글 화면 셋의 길 변수를 한 곳에서 꺼낸다(정리 잡 반복 320).
//
// 길 패턴(`/community/board/:postId`), 길 짓기(`'/community/board/$postId'`),
// 라우터 읽기(`pathParameters['postId']`)가 따로 적혀 있었다. 한 곳만
// 바뀌면 알림·목록에서 연 글이 빈 id로 열려 '없는 글'이 된다.
//
// 실행: flutter test test/core/app/router/community_route_params_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/app/router/app_routes.dart';

void main() {
  final cases = [
    (
      pattern: AppRoutes.communityBoardViewPath,
      param: AppRoutes.postIdParam,
      build: AppRoutes.communityBoardViewPathOf,
      old: '/community/board/',
    ),
    (
      pattern: AppRoutes.communityQuestionViewPath,
      param: AppRoutes.questionIdParam,
      build: AppRoutes.communityQuestionViewPathOf,
      old: '/community/question/',
    ),
    (
      pattern: AppRoutes.communityVoteViewPath,
      param: AppRoutes.voteIdParam,
      build: AppRoutes.communityVoteViewPathOf,
      old: '/community/vote/',
    ),
  ];

  test('길과 변수 이름은 전과 같다', () {
    expect(AppRoutes.communityBoardViewPath, '/community/board/:postId');
    expect(AppRoutes.communityQuestionViewPath,
        '/community/question/:questionId');
    expect(AppRoutes.communityVoteViewPath, '/community/vote/:voteId');
  });

  test('지은 길은 전과 같은 글이다(id에 \$·: 같은 글자가 있어도)', () {
    for (final c in cases) {
      for (final id in ['abc123', r'a$1b', 'x:y']) {
        expect(c.build(id), '${c.old}$id', reason: '${c.pattern} $id');
      }
    }
  });

  test('지은 길의 변수 자리를 라우터가 읽는 이름으로 되읽으면 같은 id', () {
    for (final c in cases) {
      final pattern = c.pattern.split('/');
      final built = c.build('p1').split('/');
      expect(built.length, pattern.length, reason: c.pattern);
      final at = pattern.indexOf(':${c.param}');
      expect(at, greaterThan(0), reason: c.pattern);
      expect(built[at], 'p1', reason: c.pattern);
    }
  });

  test('라우터는 변수 이름을 손으로 적지 않는다', () {
    final router =
        File('lib/core/app/router/app_router.dart').readAsStringSync();
    expect(RegExp(r"pathParameters\['").hasMatch(router), isFalse);
    for (final p in [
      'AppRoutes.postIdParam',
      'AppRoutes.questionIdParam',
      'AppRoutes.voteIdParam',
    ]) {
      expect(router, contains('pathParameters[$p]'), reason: p);
    }
  });
}
