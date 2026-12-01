// 커뮤니티 메뉴 줄의 색 열쇠(정리 잡 반복 149).
//
// 메뉴를 만드는 쪽이 `colorKey`를 적고, 메뉴 줄이 그 열쇠로 배경·아이콘 색을
// 고른다. 글자가 어긋나면 **기본 회색**으로 떨어진다 - 터지지 않고 조용히
// 색만 빠진다.
//
// 게시판 종류 값과 글자는 같지만 **다른 것**이라 따로 둔다(반복 146).
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_colors.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/features/community/menu/data/factories/community_menu_section_factory.dart';
import 'package:parrokit/features/community/menu/domain/entities/community_menu_entry.dart';
import 'package:parrokit/features/community/menu/presentation/widgets/community_menu_tile.dart';

void main() {
  String code(String path) => File(path)
      .readAsLinesSync()
      .where((line) => !line.trimLeft().startsWith('//'))
      .join('\n');

  Future<Color?> iconColorOf(WidgetTester tester, String colorKey) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: CommunityMenuTile(
          item: CommunityMenuEntry(
              title: '줄', iconKey: 'article', colorKey: colorKey),
        ),
      ),
    ));
    final leading = tester.widget<Icon>(find
        .descendant(of: find.byType(ListTile), matching: find.byType(Icon))
        .first);
    return leading.color;
  }

  testWidgets('열쇠마다 제 색을 고른다', (tester) async {
    expect(await iconColorOf(tester, menuColorBoard),
        AppColors.communityBoardAccent);
    expect(await iconColorOf(tester, menuColorQuestion),
        AppColors.communityQuestionAccent);
    expect(await iconColorOf(tester, menuColorVote),
        AppColors.communityVoteAccent);
  });

  testWidgets('설정 줄은 기본 색이다', (tester) async {
    final settings = await iconColorOf(tester, menuColorSettings);
    for (final accent in [
      AppColors.communityBoardAccent,
      AppColors.communityQuestionAccent,
      AppColors.communityVoteAccent,
    ]) {
      expect(settings, isNot(accent));
    }
  });

  testWidgets('모르는 열쇠는 기본 색으로 떨어진다', (tester) async {
    // 이 기울기가 있어서 어긋나도 터지지 않는다 - 그래서 아래 검사가 필요하다.
    final fallback = await iconColorOf(tester, 'votes');
    expect(fallback, isNot(AppColors.communityVoteAccent));
  });

  test('메뉴를 만드는 쪽이 적는 열쇠는 모두 아는 열쇠다', () {
    // 만드는 쪽이 오타를 내면 그 줄만 회색이 된다 - 설정 줄과 똑같아 보여서
    // 눈으로는 못 가린다. 실제로 만들어지는 메뉴를 훑어서 본다.
    final keys = {
      for (final section in const CommunityMenuSectionFactory().build())
        for (final category in section.categories)
          for (final item in category.items) item.colorKey,
    };
    expect(keys.difference(menuColorKeys), isEmpty);
  });

  test('손으로 적은 열쇠가 없다', () {
    for (final path in [
      'lib/features/community/menu/data/factories/community_menu_section_factory.dart',
      'lib/features/community/menu/presentation/widgets/community_menu_tile.dart',
    ]) {
      expect(RegExp(r"colorKey: '").hasMatch(code(path)), isFalse, reason: path);
      expect(RegExp(r"case '(board|vote|question)':").hasMatch(code(path)),
          isFalse,
          reason: path);
    }
  });

  test('게시판 종류 값과 섞지 않는다', () {
    final entry = code(
        'lib/features/community/menu/domain/entities/community_menu_entry.dart');
    expect(entry.contains('PostType'), isFalse,
        reason: '색 열쇠가 서버 값을 끌어다 쓰면 둘이 한 줄로 엮인다');
  });
}
