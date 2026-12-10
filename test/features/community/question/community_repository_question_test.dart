// 질문 올리기·답변 채택 콜러블(정리 잡 반복 433).
//
// 크래커가 오가서 서버 함수(createQuestion·acceptAnswer)로 한다. 앱이 보내는
// 모양이 어긋나면 서버가 거절하거나 엉뚱하게 받는다. 특히 마감 시각은 UTC로
// 보낸다 - 서버는 시간대 없는 글을 UTC로 읽어서, 한국 시각을 그대로 보내면
// 마감이 9시간 밀린다. 테스트 파일이 없었다.
//
// 실행: flutter test test/features/community/question/community_repository_question_test.dart
import 'package:cloud_functions/cloud_functions.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/data/models/post.dart';
import 'package:parrokit/features/community/shell/data/repositories/community_repository.dart';

class _Functions extends Fake implements FirebaseFunctions {
  final sent = <String, Map<String, dynamic>>{};
  final answers = <String, Object>{};
  Object? error;

  @override
  HttpsCallable httpsCallable(String name, {HttpsCallableOptions? options}) =>
      _Callable(this, name);
}

class _Callable extends Fake implements HttpsCallable {
  _Callable(this.functions, this.name);
  final _Functions functions;
  final String name;

  @override
  Future<HttpsCallableResult<T>> call<T>([dynamic parameters]) async {
    functions.sent[name] = Map<String, dynamic>.from(parameters as Map);
    if (functions.error != null) throw functions.error!;
    return _Result<T>(functions.answers[name] as T);
  }
}

class _Result<T> extends Fake implements HttpsCallableResult<T> {
  _Result(this.data);
  @override
  final T data;
}

Post _question({DateTime? expireAt, int reward = 0}) => Post(
      id: 'q_12345678',
      postType: questionPostType,
      category: '영어',
      title: '이 표현 맞나요?',
      content: '내용',
      snippet: '내용',
      authorId: 'me',
      authorNickname: '앵무',
      rewardCrackers: reward,
      expireAt: expireAt,
    );

void main() {
  late _Functions functions;
  late CommunityRepository repo;

  setUp(() {
    functions = _Functions();
    repo = CommunityRepository(
        firestore: FakeFirebaseFirestore(), functions: functions);
  });

  group('질문 올리기', () {
    test('글을 보내고, 보상은 넘긴 액수로, 서버가 돌려준 글을 쓴다', () async {
      functions.answers['createQuestion'] = <Object?, Object?>{
        'post': _question(reward: 300).copyWith(title: '서버가 다듬은 제목').toJson(),
      };
      final saved = await repo.addQuestion(_question(reward: 0), 'me', 300);

      final post = functions.sent['createQuestion']!['post'] as Map;
      expect(post['id'], 'q_12345678');
      expect(post['rewardCrackers'], 300);
      expect(saved.title, '서버가 다듬은 제목');
    });

    test('마감 시각은 UTC로 보낸다(9시간 밀리지 않게)', () async {
      final local = DateTime(2026, 12, 10, 21, 30); // 기기 시각(시간대 있음)
      functions.answers['createQuestion'] = <Object?, Object?>{
        'post': _question().toJson(),
      };
      await repo.addQuestion(_question(expireAt: local), 'me', 0);

      final sentAt =
          (functions.sent['createQuestion']!['post'] as Map)['expireAt'];
      expect(sentAt, local.toUtc().toIso8601String());
      expect(sentAt, endsWith('Z'));
      expect(DateTime.parse(sentAt as String).isAtSameMomentAs(local), isTrue);
    });

    test('서버가 거절하면 서버의 까닭으로 던진다', () async {
      functions.error = FirebaseFunctionsException(
          code: 'failed-precondition', message: '크래커가 부족해요.');
      await expectLater(repo.addQuestion(_question(), 'me', 100),
          throwsA(predicate((e) => '$e'.contains('크래커가 부족해요.'))));
    });
  });

  group('답변 채택', () {
    test('글과 댓글 id만 보낸다(액수·답변자는 서버가 읽는다)', () async {
      functions.answers['acceptAnswer'] = <Object?, Object?>{};
      await repo.acceptAnswer(
          postId: 'q1', commentId: 'c1', answererId: 'u2', rewardCrackers: 999);
      expect(
          functions.sent['acceptAnswer'], {'postId': 'q1', 'commentId': 'c1'});
    });

    test('서버가 거절하면 그 까닭으로 던진다', () async {
      functions.error = FirebaseFunctionsException(
          code: 'permission-denied', message: '질문을 쓴 사람만 채택할 수 있어요.');
      await expectLater(
          repo.acceptAnswer(
              postId: 'q1',
              commentId: 'c1',
              answererId: 'u2',
              rewardCrackers: 1),
          throwsA(predicate((e) => '$e'.contains('질문을 쓴 사람만'))));
    });
  });
}
