import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:parrokit/features/community/shell/domain/usecases/user_action/user_action_usecases.dart';
import 'mocks.mocks.dart';

void main() {
  late MockCommunityRepository mockRepository;

  setUp(() {
    mockRepository = MockCommunityRepository();
    SharedPreferences.setMockInitialValues({});
  });

  group('UserActionUseCases', () {
    test('ToggleLikeUseCase - 정상적으로 상태를 토글해야 한다', () async {
      final toggleLikeUseCase = ToggleLikeUseCase(mockRepository);

      when(mockRepository.toggleLike(any, any, any))
          .thenAnswer((_) async => {});

      await toggleLikeUseCase.execute('post_123', 'user_1', true);

      verify(mockRepository.toggleLike('post_123', 'user_1', true)).called(1);
    });

    test('ToggleScrapUseCase - 정상적으로 상태를 토글해야 한다', () async {
      final toggleScrapUseCase = ToggleScrapUseCase(mockRepository);

      when(mockRepository.toggleScrap(any, any, any))
          .thenAnswer((_) async => {});

      await toggleScrapUseCase.execute('post_123', 'user_1', false);

      verify(mockRepository.toggleScrap('post_123', 'user_1', false)).called(1);
    });

    test('LoadUserActionsUseCase - 저장된 유저 액션을 반환해야 한다', () async {
      final loadUserActionsUseCase = LoadUserActionsUseCase(mockRepository);

      when(mockRepository.getUserPostActions(any, any))
          .thenAnswer((_) async => {
                'isLiked': true,
                'isScrapped': false,
              });

      final result = await loadUserActionsUseCase.execute('post_123', 'user_1');

      expect(result['isLiked'], true);
      expect(result['isScrapped'], false);
    });

    test(
        'IncrementViewCountUseCase - 조회수를 처음 증가시키면 true 반환하고 SharedPreferences에 저장한다',
        () async {
      final incrementViewCountUseCase =
          IncrementViewCountUseCase(mockRepository);

      when(mockRepository.incrementViewCount(any)).thenAnswer((_) async => {});

      final result =
          await incrementViewCountUseCase.execute('post_123', userId: 'user_1');

      expect(result, true);
      verify(mockRepository.incrementViewCount('post_123')).called(1);

      // 두 번째 호출 시 24시간이 지나지 않았으므로 false 반환 및 repository 미호출
      final result2 =
          await incrementViewCountUseCase.execute('post_123', userId: 'user_1');
      expect(result2, false);
      verifyNever(mockRepository.incrementViewCount('post_123'));
    });

    // 로그인 안 한 사람의 조회 기록은 손님 이름(`guest`) 키에 둔다. 키 이름이
    // 바뀌면 그 기기에 남은 기록을 못 찾아 24시간 안에 또 센다(반복 409).
    test('IncrementViewCountUseCase - 손님은 viewed_guest_ 키로 적고 읽는다', () async {
      final useCase = IncrementViewCountUseCase(mockRepository);
      when(mockRepository.incrementViewCount(any)).thenAnswer((_) async => {});

      expect(await useCase.execute('post_9'), true);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('viewed_guest_post_9'), isNotNull);

      // 전에 적어 둔 손님 기록이 있으면 세지 않는다.
      SharedPreferences.setMockInitialValues(
          {'viewed_guest_post_8': DateTime.now().toIso8601String()});
      expect(await useCase.execute('post_8'), false);
      verifyNever(mockRepository.incrementViewCount('post_8'));
    });
  });
}
