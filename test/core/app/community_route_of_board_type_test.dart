// 게시판 종류 → 글 화면 길(정리 잡 반복 153).
//
// 알림을 누르면 이 길로 간다. **서버도 푸시에 같은 길을 담아 보낸다**
// (`functions/src/communityNotifications.ts`의 `buildRoutePath`). 둘이
// 어긋나면 같은 알림이 앱 안에서 누를 때와 푸시로 열 때 다른 화면을 연다.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/app/router/app_routes.dart';
import 'package:parrokit/data/models/post.dart';

void main() {
  test('종류마다 제 화면으로 간다', () {
    expect(AppRoutes.communityViewPathOf(questionPostType, 'p1'),
        AppRoutes.communityQuestionViewPathOf('p1'));
    expect(AppRoutes.communityViewPathOf(votePostType, 'p1'),
        AppRoutes.communityVoteViewPathOf('p1'));
    expect(AppRoutes.communityViewPathOf(boardPostType, 'p1'),
        AppRoutes.communityBoardViewPathOf('p1'));
  });

  test('모르는 종류는 게시판 화면으로 간다', () {
    // 서버의 default와 같은 기울기다.
    expect(AppRoutes.communityViewPathOf('unknown', 'p1'),
        AppRoutes.communityBoardViewPathOf('p1'));
  });

  test('서버가 만드는 길과 같다', () {
    final server = File('functions/src/communityNotifications.ts')
        .readAsStringSync()
        .replaceAll(RegExp(r'\s+'), ' ');
    final start = server.indexOf('function buildRoutePath(');
    expect(start, greaterThan(-1), reason: '서버의 buildRoutePath를 못 찾았다');
    // `}`로 끊으면 `${postId}` 안의 괄호에서 끊긴다. 함수 하나는 짧으니 넉넉히 자른다.
    final body = server.substring(start, start + 400);

    String serverPathOf(String type) {
      final at = body.indexOf('case "$type":');
      expect(at, greaterThan(-1), reason: '서버에 case "$type"이 없다');
      final ret = RegExp(r'return `([^`]+)`').firstMatch(body.substring(at))!;
      return ret.group(1)!.replaceAll(r'${postId}', 'p1');
    }

    expect(serverPathOf(questionPostType),
        AppRoutes.communityViewPathOf(questionPostType, 'p1'));
    expect(serverPathOf(votePostType),
        AppRoutes.communityViewPathOf(votePostType, 'p1'));

    final fallback = RegExp(r'default: return `([^`]+)`').firstMatch(body)!;
    expect(fallback.group(1)!.replaceAll(r'${postId}', 'p1'),
        AppRoutes.communityViewPathOf(boardPostType, 'p1'));
  });
}
