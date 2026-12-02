// 내 활동 목록·보관함 클립 화면의 질의 키를 한 곳에서 꺼낸다(정리 잡 반복
// 319).
//
// 활동 목록 주소를 짓는 함수(`communityActivityPathOf`)와 라우터가
// 'boardType'·'activityType'을, 대시보드 콜렉션 카드와 라우터가
// 'collectionId'를 따로 손으로 적었다. 한쪽만 바뀌면 활동 목록이
// 'unknown'으로 비거나 보관함이 고른 콜렉션 대신 처음 화면을 연다.
//
// 실행: flutter test test/core/app/router/route_query_keys_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/app/router/app_routes.dart';

void main() {
  test('키 값은 전과 같다', () {
    expect(AppRoutes.boardTypeQuery, 'boardType');
    expect(AppRoutes.activityTypeQuery, 'activityType');
    expect(AppRoutes.collectionIdQuery, 'collectionId');
  });

  test('활동 목록 주소는 전과 같은 글이고, 라우터 키로 되읽힌다', () {
    final path = AppRoutes.communityActivityPathOf(
        boardType: 'question', activityType: 'liked');
    expect(path, '/community/activity?boardType=question&activityType=liked');
    final uri = Uri.parse(path);
    expect(uri.path, AppRoutes.communityActivityPath);
    expect(uri.queryParameters[AppRoutes.boardTypeQuery], 'question');
    expect(uri.queryParameters[AppRoutes.activityTypeQuery], 'liked');
  });

  test('키를 손으로 적는 곳이 없다', () {
    final hand = RegExp(
        r"queryParameters\['(boardType|activityType|collectionId)'\]|\{'collectionId':");
    final owners = <String>[];
    for (final file in Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))) {
      if (hand.hasMatch(file.readAsStringSync())) owners.add(file.path);
    }
    expect(owners, isEmpty);

    final router = File('lib/core/app/router/app_router.dart')
        .readAsStringSync()
        .replaceAll(RegExp(r'\s+'), '');
    for (final key in [
      'AppRoutes.boardTypeQuery',
      'AppRoutes.activityTypeQuery',
      'AppRoutes.collectionIdQuery',
    ]) {
      expect(router, contains('queryParameters[$key]'), reason: key);
    }
    expect(
        File('lib/features/home/dashboard/presentation/sections/collections_section.dart')
            .readAsStringSync(),
        contains('{AppRoutes.collectionIdQuery: id.toString()}'));
  });
}
