// 라이브러리 '태그로 보기'(정리 잡 반복 205, `tag_filter_provider` 커버리지 0 / 194줄).
//
// 고른 태그 **중 하나라도** 단 클립을 모은다(OR). 결과는 클립 id 순, 각 클립은 구간(시작
// 순)·태그와 함께 온다. 태그가 바뀐 뒤 거르면 그 바뀐 것이 반영돼야 한다(지켜보기).
// 느린 조회가 나중에 끝나 새 필터 결과를 덮지 않는다(요청 번호).
//
// 실행: flutter test test/features/collection/library/tag_filter_provider_test.dart
import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/data/local/app_database.dart';
import 'package:parrokit/features/collection/library/presentation/providers/tag_filter_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late TagFilterProvider filter;
  late Map<String, int> tags;
  late Map<String, int> clips;

  Future<int> clip(String title) =>
      db.into(db.clips).insert(ClipsCompanion.insert(
          title: title, filePath: '/nope.mp4', durationMs: 1));

  Future<void> tag(String clipName, String tagName) =>
      db.into(db.clipTags).insert(ClipTagsCompanion.insert(
          clipId: clips[clipName]!, tagId: tags[tagName]!));

  setUp(() async {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    filter = TagFilterProvider(db);
    tags = {
      for (final n in ['일본어', '영어', '노래', '빈'])
        n: await db.into(db.tags).insert(TagsCompanion.insert(name: n)),
    };
    clips = {
      for (final n in ['a', 'b', 'c', 'd']) n: await clip(n)
    };
    await tag('a', '일본어');
    await tag('b', '영어');
    await tag('c', '일본어');
    await tag('c', '노래');
    // d는 태그 없음.
  });

  tearDown(() async {
    filter.dispose();
    await db.close();
  });

  List<String> titles() => [for (final i in filter.items) i.clip.title];

  test('고른 태그 중 하나라도 단 클립을 id 순으로 모은다(OR)', () async {
    final ids = await filter.applyOrByTagNames(['노래', '영어']);
    expect(ids, [clips['b'], clips['c']]);
    await filter.applyNow();
    expect(titles(), ['b', 'c']);
  });

  test('태그 순서와 상관없이 클립 id 순이다', () async {
    // 일본어(a, c)를 먼저 모으고 영어(b)를 더하면 모인 차례는 a, c, b다.
    expect(await filter.applyOrByTagNames(['일본어', '영어']),
        [clips['a'], clips['b'], clips['c']]);
  });

  test('겹치는 클립은 한 번만', () async {
    expect(await filter.applyOrByTagNames(['일본어', '노래']),
        [clips['a'], clips['c']]);
  });

  test('태그가 없거나 아무도 안 단 태그면 비운다', () async {
    expect(await filter.applyOrByTagNames([]), isEmpty);
    expect(await filter.applyOrByTagNames(['빈']), isEmpty);
    expect(await filter.applyOrByTagNames(['없는 태그']), isEmpty);
    await filter.applyNow();
    expect(filter.items, isEmpty);
  });

  test('클립마다 구간은 시작 순, 태그는 단 것 모두', () async {
    for (final start in [300, 100, 200]) {
      await db.into(db.segments).insert(SegmentsCompanion.insert(
          clipId: clips['c']!,
          startMs: start,
          endMs: start + 50,
          original: 'o$start',
          pron: '',
          trans: ''));
    }
    // 다른 클립의 구간은 섞지 않는다(정리 잡 반복 925). 구간이 c에만 있어서 구간
    // 고르기의 `..where(clipId)`를 빼도 통과했다 - 빠지면 클립마다 모든 클립의 구간이 붙는다.
    await db.into(db.segments).insert(SegmentsCompanion.insert(
        clipId: clips['a']!,
        startMs: 50,
        endMs: 60,
        original: 'a 구간',
        pron: '',
        trans: ''));
    await filter.applyOrByTagNames(['노래']);
    await filter.applyNow();
    final item = filter.items.single;
    expect([for (final s in item.segments) s.startMs], [100, 200, 300]);
    expect({for (final t in item.tags) t.name}, {'일본어', '노래'});
    expect(item.thumbnail, isNull, reason: '영상이 없으면 썸네일 없이 넘어간다(던지지 않는다)');
  });

  test('전체 보기는 모든 클립을 id 순으로', () async {
    await filter.showAll();
    expect(titles(), ['a', 'b', 'c', 'd']);
  });

  test('지켜보는 중에 태그를 새로 달면 다음 거르기에 들어온다', () async {
    await filter.startWatching();
    expect(await filter.applyOrByTagNames(['영어']), [clips['b']]);
    await tag('d', '영어');
    await pumpEventQueue();
    expect(await filter.applyOrByTagNames(['영어']), [clips['b'], clips['d']]);
  });

  test('지켜보는 중에 태그를 떼면 다음 거르기에서 빠진다', () async {
    await filter.startWatching();
    expect(await filter.applyOrByTagNames(['일본어']), [clips['a'], clips['c']]);
    await (db.delete(db.clipTags)
          ..where((t) =>
              t.clipId.equals(clips['a']!) & t.tagId.equals(tags['일본어']!)))
        .go();
    await pumpEventQueue();
    expect(await filter.applyOrByTagNames(['일본어']), [clips['c']]);
  });

  test('지금 동작: 지켜보지 않으면 한 번 읽은 태그 색인은 그대로다', () async {
    expect(await filter.applyOrByTagNames(['영어']), [clips['b']]);
    await tag('d', '영어');
    expect(await filter.applyOrByTagNames(['영어']), [clips['b']],
        reason: '화면은 startWatching을 부른다 - 안 부르면 묵은 색인');
  });

  test('결과가 같으면 다시 알리지 않는다(깜빡임 방지)', () async {
    await filter.applyOrByTagNames(['영어']);
    await filter.applyNow();
    final version = filter.resultsVersion;
    await filter.applyNow();
    expect(filter.resultsVersion, version);
    await filter.applyOrByTagNames(['일본어']);
    await filter.applyNow();
    expect(filter.resultsVersion, version + 1);
  });

  // 고른 태그는 결과로 본다(반복 422에 '고른 이름' 게터·비우기·바꾸기를 지웠다 -
  // 지운 예전 보관함만 쓰던 것).
  test('태그 고르기: 토글·추가·빼기가 거르는 결과에 그대로 든다', () async {
    Future<List<String>> settled() async {
      await Future<void>.delayed(const Duration(milliseconds: 450));
      await pumpEventQueue();
      return titles();
    }

    filter.toggleTag('영어');
    filter.addTag('노래');
    filter.addTag('노래');
    expect(await settled(), ['b', 'c']);
    filter.toggleTag('영어');
    expect(await settled(), ['c']);
    filter.removeTag('노래');
    expect(await settled(), isEmpty);
  });

  test('태그를 고르면 잠깐 뒤(300ms) 거르고 결과를 채운다', () async {
    filter.toggleTag('영어');
    await Future<void>.delayed(const Duration(milliseconds: 450));
    await pumpEventQueue();
    expect(titles(), ['b']);
  });

  // 반복 714: 읽는 중 표시(`_setLoading`의 `_isLoading == v`면 그만, 끝날 때
  // `requestId == _applyRequestId`면 내림)를 `!=`로 바꿔도 통과했다. 그러면
  // 읽는 중이 아예 안 뜨거나, 다 읽어도 읽는 중이 안 내려간다.
  test('읽는 동안만 읽는 중이고, 다 읽으면 내린다', () async {
    final reading = filter.applyNow();
    expect(filter.isLoading, isTrue);
    await reading;
    expect(filter.isLoading, isFalse);
  });

  test('겹쳐 부르면 마지막 것이 끝날 때 읽는 중을 내린다', () async {
    final first = filter.applyNow();
    final second = filter.applyNow();
    await first;
    await second;
    expect(filter.isLoading, isFalse);
  });
}
