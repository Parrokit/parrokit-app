import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:parrokit/data/models/post.dart';
import 'package:parrokit/features/community/shell/domain/usecases/question/add_question_usecase.dart';
import 'package:parrokit/features/community/shell/domain/usecases/question/accept_answer_usecase.dart';
import 'mocks.mocks.dart';

void main() {
  late MockCommunityRepository mockRepository;
  late MockCommunityImageService mockImageService;

  setUp(() {
    mockRepository = MockCommunityRepository();
    mockImageService = MockCommunityImageService();
  });

  group('QuestionUseCases', () {
    test('AddQuestionUseCase - 정상적으로 질문 포스트가 추가되어야 한다', () async {
      final addQuestionUseCase =
          AddQuestionUseCase(mockRepository, mockImageService);

      when(mockRepository.generatePostId()).thenReturn('q_123');
      final dummyPost = Post(
        id: 'q_123',
        postType: 'question',
        category: '질문',
        title: '질문 제목',
        content: '질문 내용',
        authorId: 'user_1',
        authorNickname: 'Nickname',
        snippet: 'snippet',
      );
      when(mockRepository.addQuestion(any, any, any))
          .thenAnswer((_) async => dummyPost);

      await addQuestionUseCase.execute(
        title: '질문 제목',
        content: '질문 내용',
        category: '질문',
        authorId: 'user_1',
        authorNickname: 'Nickname',
        rewardCrackers: 100,
        expireAt: DateTime.now().add(const Duration(days: 1)),
      );

      verify(mockRepository.generatePostId()).called(1);
      verify(mockRepository.addQuestion(any, 'user_1', 100)).called(1);
    });

    // 질문 글을 '질문'이 아닌 글자로 저장하면 질문 목록에 영영 안 나온다.
    // 서버에 그대로 쌓이므로 앱을 고쳐도 이미 올라간 질문은 안 돌아온다
    // (정리 잡 반복 151).
    test('AddQuestionUseCase - 질문 종류로 저장한다', () async {
      final addQuestionUseCase =
          AddQuestionUseCase(mockRepository, mockImageService);
      when(mockRepository.generatePostId()).thenReturn('q_456');
      when(mockRepository.addQuestion(any, any, any)).thenAnswer(
          (invocation) async => invocation.positionalArguments[0] as Post);

      await addQuestionUseCase.execute(
        title: '질문 제목',
        content: '질문 내용',
        category: '질문',
        authorId: 'user_1',
        authorNickname: 'Nickname',
        rewardCrackers: 100,
        expireAt: DateTime.now().add(const Duration(days: 1)),
      );

      final saved = verify(mockRepository.addQuestion(captureAny, any, any))
          .captured
          .single as Post;
      expect(saved.postType, questionPostType);
      // 서버에 쌓이는 글자 그대로다. 질문 목록이 이 글자로 거른다.
      expect(saved.toJson()[postTypeField], 'question');
    });

    test('AcceptAnswerUseCase - 정상적으로 채택되어야 한다', () async {
      final acceptAnswerUseCase = AcceptAnswerUseCase(mockRepository);

      when(mockRepository.acceptAnswer(
        postId: anyNamed('postId'),
        commentId: anyNamed('commentId'),
        answererId: anyNamed('answererId'),
        rewardCrackers: anyNamed('rewardCrackers'),
      )).thenAnswer((_) async => {});

      await acceptAnswerUseCase.execute(
        postId: 'q_123',
        commentId: 'c_123',
        answererId: 'user_2',
        rewardCrackers: 100,
      );

      verify(mockRepository.acceptAnswer(
        postId: 'q_123',
        commentId: 'c_123',
        answererId: 'user_2',
        rewardCrackers: 100,
      )).called(1);
    });
  });
}
