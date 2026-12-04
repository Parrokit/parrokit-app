// 클립의 구간·태그 이름을 읽는 곳(정리 잡 반복 565).
//
// 태그 이름 목록은 서버 메타데이터·드라이브 metadata.json·편집 화면 불러오기가
// 함께 쓴다. 이름 차례로 줄 세우는 것을 거꾸로 하거나 빼도 이 파일을 부르는
// 테스트 여덟 파일이 다 통과했다. 차례가 흔들리면 같은 클립의 메타데이터가
// 올릴 때마다 달라 보이고, 편집 화면의 태그 칩 차례도 열 때마다 바뀐다.
//
// 실행: flutter test test/core/domain/collection_clip/clip_detail_query_test.dart
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/domain/collection_clip/data/datasources/clip_detail_query_datasource.dart';
import 'package:parrokit/data/local/app_database.dart';

void main() {
  late AppDatabase db;
  late ClipDetailQueryDatasource query;

  setUp(() {
    db = AppDatabase.withExecutor(NativeDatabase.memory());
    query = ClipDetailQueryDatasource(db);
  });
  tearDown(() => db.close());

  Future<int> clip() => db
      .into(db.clips)
      .insert(ClipsCompanion.insert(title: 'c', filePath: '', durationMs: 1));

  Future<void> tag(int clipId, String name) async {
    final tagId =
        await db.into(db.tags).insert(TagsCompanion.insert(name: name));
    await db
        .into(db.clipTags)
        .insert(ClipTagsCompanion.insert(clipId: clipId, tagId: tagId));
  }

  test('태그 이름은 이름 차례로, 빈 이름과 겹친 이름은 하나로', () async {
    final mine = await clip();
    final other = await clip();
    for (final name in ['여행', '', '공항', '여행', 'Airport']) {
      await tag(mine, name);
    }
    await tag(other, '남의 태그');

    expect(await query.tagNamesForClip(mine), ['Airport', '공항', '여행']);
  });

  test('구간은 시작 시각 차례로, 그 클립 것만', () async {
    final mine = await clip();
    final other = await clip();
    Future<void> seg(int clipId, int startMs) =>
        db.into(db.segments).insert(SegmentsCompanion.insert(
            clipId: clipId,
            startMs: startMs,
            endMs: startMs + 500,
            original: '$startMs',
            pron: '',
            trans: ''));
    await seg(mine, 3000);
    await seg(other, 500);
    await seg(mine, 1000);
    await seg(mine, 2000);

    expect([for (final s in await query.segmentsForClip(mine)) s.startMs],
        [1000, 2000, 3000]);
  });
}
