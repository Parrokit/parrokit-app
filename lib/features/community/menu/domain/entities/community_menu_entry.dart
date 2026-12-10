/// 메뉴 줄의 **색 열쇠** 셋(정리 잡 반복 149).
///
/// 메뉴를 만드는 쪽(`community_menu_section_factory.dart`)이 적고, 메뉴 줄
/// (`community_menu_tile.dart`)이 이 열쇠로 배경·아이콘 색을 고른다. 글자가
/// 어긋나면 **기본 회색**으로 떨어진다 - 터지지 않고 조용히 색만 빠진다.
///
/// 게시판 종류 값(`boardPostType` 등)과 **글자가 같지만 다른 것**이다.
/// 저쪽은 서버에 쌓이고 조회에 들어가는 값이고, 이쪽은 색 이름이다. 묶으면
/// 서버 값과 색이 한 줄로 엮인다(반복 146에서 정했다).
const String menuColorBoard = 'board';
const String menuColorQuestion = 'question';
const String menuColorVote = 'vote';

/// 설정류 줄(알림 설정·차단한 사용자). 따로 색을 정하지 않아 메뉴 줄이
/// **기본 색**을 쓴다.
///
/// 전에는 이 열쇠가 손으로 적힌 채 메뉴 줄의 갈래에 **안 걸려서** 기본 색을
/// 얻고 있었다. 그러면 오타 난 열쇠와 설정 줄이 똑같이 회색으로 보여서
/// 구별이 안 된다. 이름을 붙여 두고, 쓰이는 열쇠가 모두 아는 열쇠인지
/// 테스트가 본다.
const String menuColorSettings = 'settings';

/// 색이 정해진 열쇠. 이 밖의 열쇠는 기본 색을 쓴다.
const Set<String> menuAccentColorKeys = {
  menuColorBoard,
  menuColorQuestion,
  menuColorVote,
};

/// 메뉴가 쓰는 열쇠 전부. 여기 없는 열쇠가 쓰이면 오타다.
const Set<String> menuColorKeys = {
  ...menuAccentColorKeys,
  menuColorSettings,
};

class CommunityMenuSectionEntry {
  const CommunityMenuSectionEntry({
    required this.title,
    required this.categories,
  });

  final String title;
  final List<CommunityMenuCategoryEntry> categories;
}

class CommunityMenuCategoryEntry {
  const CommunityMenuCategoryEntry({
    required this.title,
    required this.items,
  });

  final String? title;
  final List<CommunityMenuEntry> items;
}

class CommunityMenuEntry {
  const CommunityMenuEntry({
    required this.title,
    required this.iconKey,
    required this.colorKey,
    this.boardType,
    this.activityType,
    this.routePath,
  });

  final String title;
  final String iconKey;
  final String colorKey;
  final String? boardType;
  final String? activityType;
  final String? routePath;
}
