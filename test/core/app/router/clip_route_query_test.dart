// 클립 재생 주소의 질의 키를 한 곳에서 꺼낸다(정리 잡 반복 315).
//
// 라우터는 `?clipId=`를 읽고, 화면들은 그 키를 열두 자리에서 저마다
// 붙였다(문자열로 짓기·이름 붙인 이동·고치기). 한쪽만 바뀌면 그 길로 연 플레이어가
// '잘못된 주소' 화면이 된다 — 조용하다.
//
// 실행: flutter test test/core/app/router/clip_route_query_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/app/router/app_routes.dart';

void main() {
  test('재생 주소는 /clips/play?clipId=7 꼴이다', () {
    expect(AppRoutes.clipIdQuery, 'clipId');
    expect(AppRoutes.clipsPlayPathOf(7), '/clips/play?clipId=7');
  });

  test('만든 주소를 라우터가 읽는 키로 되읽으면 같은 id다', () {
    final uri = Uri.parse(AppRoutes.clipsPlayPathOf(42));
    expect(uri.path, '${AppRoutes.clipsPath}/${AppRoutes.clipsPlayPath}');
    expect(int.tryParse(uri.queryParameters[AppRoutes.clipIdQuery] ?? ''), 42);
  });

  // 반복 316: 보관함 셋이 재생 주소를 이 함수로 짓는다.
  test('보관함 홈·태그·폴더는 재생 주소를 함수로 짓는다', () {
    for (final (path, n) in [
      ('lib/features/collection/library/presentation/clip_library_home.dart', 1),
      (
        'lib/features/collection/library/presentation/sections/library_tag_section.dart',
        1
      ),
      (
        'lib/features/collection/library/presentation/sections/library_folder_section.dart',
        1
      ),
    ]) {
      final code = File(path).readAsStringSync();
      expect('AppRoutes.clipsPlayPathOf('.allMatches(code).length, n,
          reason: path);
      expect(code, isNot(contains('AppRoutes.clipsPlayPath}')), reason: path);
    }
  });

  test('라우터는 키를 손으로 적지 않는다', () {
    final code =
        File('lib/core/app/router/app_router.dart').readAsStringSync();
    expect(code, isNot(contains("queryParameters['clipId']")));
    expect(
        'queryParameters[AppRoutes.clipIdQuery]'.allMatches(code).length, 2,
        reason: '재생·고치기');
  });

  // 아직 손으로 적은 자리. 다음 조각에서 옮기면 이 표가 줄어든다.
  test('키를 손으로 붙이는 자리는 이것뿐이다', () {
    final pattern = RegExp(r"\?clipId=|\{'clipId':");
    final left = <String, int>{};
    for (final file in Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        // 키를 정한 곳 자신은 뺀다(설명 주석에 예가 있다).
        .where((f) => f.path != 'lib/core/app/router/app_routes.dart')) {
      final n = pattern.allMatches(file.readAsStringSync()).length;
      if (n > 0) left[file.path] = n;
    }
    expect(left, {
      'lib/features/collection/library/presentation/widgets/clip_list_view.dart':
          1,
      'lib/features/home/dashboard/presentation/sections/random_subtitle_section.dart':
          1,
      'lib/features/collection/clip/shorts/presentation/shorts_screen.dart': 1,
      'lib/features/collection/library/presentation/clip_discover_screen.dart':
          2,
      'lib/features/collection/clip/player/presentation/clip_player_screen.dart':
          1,
      // 사용자의 커밋 안 된 작업이 있는 파일이라 이 루프가 건드리지 않는다.
      'lib/features/collection/shell/presentation/collection_shell_screen.dart':
          1,
    });
  });
}
