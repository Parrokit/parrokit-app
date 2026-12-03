// 질문 상태 값 셋(정리 잡 반복 406).
//
// `'waiting'`·`'resolved'`·`'expired'`는 `questionStatus` 칸에 들어가고,
// 서버(`functions/src/questions.ts`의 채택·마감)도 같은 글자를 쓴다. 전에는
// 일곱 파일 열다섯 곳에 손으로 적혀 있었다. 오타 하나면 그 화면만 조용히
// 틀린다 - 필터가 비거나, 채택한 질문에 답변 단추가 다시 뜬다.
//
// 이번에 모델·질문 목록·필터·질문 보기를 옮겼다. 남은 셋(Provider·UseCase·
// 가짜 데이터)은 다음 조각이다. 그동안 **새로 생기는 것은 막는다**.
//
// 실행: flutter test test/features/community/question_status_value_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/data/models/post.dart';
import 'package:parrokit/features/community/question/presentation/question_filter.dart';
import 'package:parrokit/features/community/shell/domain/data/community_filters.dart';

/// 아직 옮기지 못한 곳. 옮기면 여기서 뺀다.
const _notYetMoved = {
  'lib/features/community/question/presentation/provider/community_provider_question.dart',
  'lib/features/community/shell/domain/usecases/question/add_question_usecase.dart',
  'lib/features/community/shell/data/debug_fake_community.dart',
};

Post _question(String id, String status) => Post(
      id: id,
      postType: questionPostType,
      category: '영어',
      title: id,
      content: '',
      snippet: '',
      authorId: 'u1',
      authorNickname: '나',
      questionStatus: status,
      createdAt: DateTime(2026, 1, 1),
    );

void main() {
  String code(String path) => File(path)
      .readAsLinesSync()
      .where((line) => !line.trimLeft().startsWith('//'))
      .join('\n');

  test('값은 서버와 같은 글자다', () {
    // 바꾸면 이미 올라간 질문을 못 읽는다.
    expect(questionWaiting, 'waiting');
    expect(questionResolved, 'resolved');
    expect(questionExpired, 'expired');
    final server = File('functions/src/questions.ts').readAsStringSync();
    expect(server, contains('questionStatus === "$questionResolved"'));
    expect(server, contains('questionStatus === "$questionExpired"'));
    expect(server, contains('questionStatus: "$questionResolved"'));
  });

  test('셋이 서로 다르다', () {
    expect({questionWaiting, questionResolved, questionExpired}, hasLength(3));
  });

  test('칸이 없으면 답변을 기다리는 질문이다', () {
    expect(Post.fromJson(const {'id': 'q1'}).questionStatus, questionWaiting);
    expect(_question('q1', questionWaiting).questionStatus, questionWaiting);
    expect(
        Post(
          id: 'q2',
          postType: questionPostType,
          category: '영어',
          title: '',
          content: '',
          snippet: '',
          authorId: 'u1',
          authorNickname: '나',
        ).questionStatus,
        questionWaiting);
  });

  test('필터는 공용 값으로 거른다', () {
    final all = [
      _question('w', questionWaiting),
      _question('r', questionResolved),
      _question('e', questionExpired),
    ];
    String ids(String status) => questionsFor(all,
            status: status, sort: CommunityFilters.questionSort.first)
        .map((p) => p.id)
        .join();

    expect(ids(CommunityFilters.questionStatus[1]), 'w');
    expect(ids(CommunityFilters.questionStatus[2]), 'r');
    expect(ids(CommunityFilters.questionStatus[0]).split('')..sort(),
        ['e', 'r', 'w']);
  });

  // 범위로 본다(반복 101). 모델만 글자를 갖는다.
  test('lib에서 상태 글자를 손으로 적는 곳은 아직 못 옮긴 셋뿐이다', () {
    final literal = RegExp(r"""['"](waiting|resolved|expired)['"]""");
    final offenders = <String>{};
    for (final file in Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where(
            (f) => f.path.endsWith('.dart') && !f.path.endsWith('.g.dart'))) {
      if (file.path == 'lib/data/models/post.dart') continue;
      if (literal.hasMatch(code(file.path))) offenders.add(file.path);
    }
    expect(offenders, _notYetMoved);
  });

  test('모델은 글자를 한 번씩만 적는다', () {
    final model = code('lib/data/models/post.dart');
    for (final value in ['waiting', 'resolved', 'expired']) {
      expect("'$value'".allMatches(model), hasLength(1), reason: value);
    }
  });
}
