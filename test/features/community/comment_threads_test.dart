// 댓글을 '댓글과 그 답글' 묶음으로 엮는 한 곳(정리 잡 반복 364).
//
// 게시판·질문·투표 글 보기 셋이 이 엮는 줄을 저마다 적고 있었다. 하나만
// 어긋나면 그 화면에서만 답글이 엉뚱한 댓글 밑에 붙거나 사라진다.
//
// 실행: flutter test test/features/community/comment_threads_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/data/models/comment.dart';
import 'package:parrokit/features/community/shared/presentation/comment_threads.dart';

Comment _c(String id, {String? parent}) => Comment(
      id: id,
      authorId: 'a',
      authorNickname: 'a',
      content: id,
      parentId: parent,
    );

/// 묶음을 'c1[r1,r2] c2[]' 꼴로 적는다.
String _shape(List<Comment> comments) => threadComments(comments)
    .map((t) => '${t.parent.id}[${t.replies.map((r) => r.id).join(',')}]')
    .join(' ');

void main() {
  test('아무것도 없으면 빈 목록', () {
    expect(threadComments(const []), isEmpty);
  });

  test('댓글은 받은 차례 그대로다', () {
    expect(_shape([_c('c2'), _c('c1'), _c('c3')]), 'c2[] c1[] c3[]');
  });

  test('답글은 제 댓글 밑에 받은 차례대로 붙는다', () {
    // 서버는 쓴 차례로 준다 - 답글이 다른 댓글 뒤에 섞여 온다.
    expect(
        _shape([
          _c('c1'),
          _c('c2'),
          _c('r1', parent: 'c1'),
          _c('r2', parent: 'c2'),
          _c('r3', parent: 'c1'),
        ]),
        'c1[r1,r3] c2[r2]');
  });

  test('답글이 제 댓글보다 먼저 와도 제 댓글 밑에 붙는다', () {
    expect(_shape([_c('r1', parent: 'c1'), _c('c1')]), 'c1[r1]');
  });

  // 지금 동작: 조용히 빠진다. 화면의 '댓글 N'은 이것까지 센다.
  test('제 댓글이 목록에 없는 답글은 버린다(지금 동작)', () {
    expect(_shape([_c('c1'), _c('r1', parent: 'gone')]), 'c1[]');
  });

  // 답글은 댓글이 아니라 묶음의 머리가 되지 못한다.
  test('답글에 단 답글도 버린다(지금 동작)', () {
    expect(
        _shape([
          _c('c1'),
          _c('r1', parent: 'c1'),
          _c('rr1', parent: 'r1'),
        ]),
        'c1[r1]');
  });

  test('받은 목록을 건드리지 않는다', () {
    final given = [_c('c1'), _c('r1', parent: 'c1')];
    final threads = threadComments(given);
    threads.single.replies.clear();
    expect(given.map((c) => c.id), ['c1', 'r1']);
    expect(_shape(given), 'c1[r1]');
  });

  group('손으로 적어 둔 곳이 없다', () {
    String code(String path) => File(path)
        .readAsLinesSync()
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');

    test('글 보기 셋이 이 한 곳을 거친다', () {
      for (final path in [
        'lib/features/community/board/presentation/sections/board_comments_section.dart',
        'lib/features/community/question/presentation/question_view_screen.dart',
        'lib/features/community/vote/presentation/vote_view_screen.dart',
      ]) {
        final source = code(path);
        expect('threadComments('.allMatches(source).length, 1, reason: path);
        // 답글을 골라내는 줄을 손으로 다시 적지 않는다.
        expect(source, isNot(contains('parentId != null')), reason: path);
        expect(source, isNot(contains('.parentId == parent.id')), reason: path);
      }
    });

    test('답글을 골라 제 댓글에 붙이는 곳은 한 곳이다', () {
      final owners = Directory('lib/features/community')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .where((f) => code(f.path).contains('.parentId == parent.id'))
          .map((f) => f.path)
          .toList();
      expect(owners,
          ['lib/features/community/shared/presentation/comment_threads.dart']);
    });
  });
}
