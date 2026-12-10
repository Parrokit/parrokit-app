// 쇼츠 광고 주기 저장소: 기기에 남기는 넘긴 수와 마지막 광고 시각(정리 잡 반복 280).
//
// `ShortsAdRepository`는 광고 Provider 테스트들이 메모리 가짜로 바꿔 한 번도 돌지 않았다. 앱을 다시
// 켜도 광고 주기가 이어지게 기기에 남기는 자리다. **저장 이름이 바뀌면** 앱을 올린 뒤 모두의 넘긴
// 수·마지막 광고 시각이 비어 광고가 곧바로 또 나온다(또는 늦게 나온다).
//
// - 넘긴 수: 없으면 0, 적으면 그 값 / 비우면 넘긴 수만 지우고 마지막 광고 시각은 남긴다
// - 마지막 광고 시각: 없으면 null, 적으면 그 ms
// - 저장 이름: `ad_advance_count`, `ad_last_shown_time`(지금 기기들이 이 이름으로 들고 있다)
//
// 실행: flutter test test/features/shorts/shorts_ad_repository_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/features/collection/clip/shorts/data/shorts_ad_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final repo = ShortsAdRepository();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('없으면 0과 null', () async {
    expect(await repo.loadCount(), 0);
    expect(await repo.loadLastAdTime(), isNull);
  });

  test('적은 값을 다시 읽는다', () async {
    await repo.saveCount(4);
    await repo.saveLastAdTime(1764720000000);
    expect(await repo.loadCount(), 4);
    expect(await repo.loadLastAdTime(), 1764720000000);
  });

  test('비우면 넘긴 수만 지우고 마지막 광고 시각은 남긴다', () async {
    await repo.saveCount(4);
    await repo.saveLastAdTime(1);
    await repo.clearCount();
    expect(await repo.loadCount(), 0);
    expect(await repo.loadLastAdTime(), 1);
  });

  test('지금 기기들이 들고 있는 저장 이름을 그대로 읽는다', () async {
    SharedPreferences.setMockInitialValues(
        {'ad_advance_count': 7, 'ad_last_shown_time': 42});
    expect(await repo.loadCount(), 7);
    expect(await repo.loadLastAdTime(), 42);
    await repo.saveCount(2);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('ad_advance_count'), 2);
  });
}
