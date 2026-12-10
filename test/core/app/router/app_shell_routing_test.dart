import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:parrokit/core/app/router/app_router.dart';
import 'package:parrokit/core/app/router/app_shell.dart';
import 'package:parrokit/core/state/provider/user_provider.dart';

class _User extends Fake implements UserProvider {
  @override
  final ChangeNotifier routerRefreshNotifier = ChangeNotifier();
}

void main() {
  _listeningBarRules();
  group('탭 칸 고르기', () {
    test('탭마다 제 칸이 켜진다', () {
      expect(appShellTabIndex(AppRoutes.explorePath), 0);
      expect(appShellTabIndex(AppRoutes.communityPath), 1);
      expect(appShellTabIndex(AppRoutes.dashboardPath), 2);
      expect(appShellTabIndex(AppRoutes.collectionPath), 3);
      expect(appShellTabIndex(AppRoutes.morePath), 4);
    });

    test('탭 안쪽 화면도 그 탭 칸을 켜 둔다', () {
      expect(appShellTabIndex('/community/board/abc'), 1);
      expect(appShellTabIndex('/community/notification'), 1);
      expect(appShellTabIndex('/collection/clip'), 3);
      expect(appShellTabIndex('/more/profile_edit'), 4);
      // 학습 허브는 홈 아래에 있다.
      expect(appShellTabIndex(AppRoutes.learningHubPath), 2);
    });

    test('모르는 경로는 홈으로 둔다', () {
      expect(appShellTabIndex('/'), 2);
      expect(appShellTabIndex('/no-such-place'), 2);
    });
  });

  group('탭 바를 숨기는 곳', () {
    test('전체 화면으로 쓰는 화면에서는 숨긴다', () {
      expect(appShellHidesNavBar('/clips/play'), isTrue);
      expect(appShellHidesNavBar('/clips/create'), isTrue);
      expect(appShellHidesNavBar('${AppRoutes.contentStudioBridgePath}/tts'),
          isTrue);
    });

    test('탭 화면에서는 보인다', () {
      expect(appShellHidesNavBar(AppRoutes.dashboardPath), isFalse);
      expect(appShellHidesNavBar(AppRoutes.communityPath), isFalse);
      expect(appShellHidesNavBar(AppRoutes.collectionPath), isFalse);
      expect(appShellHidesNavBar(AppRoutes.morePath), isFalse);
    });

    test("'/clips'로 시작만 해서는 숨기지 않는다", () {
      // '/clipsomething' 같은 경로가 생겨도 숨기면 안 된다.
      expect(appShellHidesNavBar('/clipsomething'), isFalse);
    });
  });

  // 반복 322: 클립 아래 화면을 상수 길로 가른다. 지은 길로 본다.
  group('클립 아래 화면(반복 322)', () {
    test('재생·고치기 주소에서는 탭 바도 듣는 중 줄도 숨긴다', () {
      for (final path in [
        AppRoutes.clipsPlayPathOf(7),
        AppRoutes.clipsEditPathOf(7, collectionName: '여행'),
      ]) {
        expect(appShellHidesNavBar(path), isTrue, reason: path);
        expect(appShellHidesListeningBar(path), isTrue, reason: path);
      }
      expect(appShellHidesListeningBar(AppRoutes.dashboardPath), isFalse);
    });

    // 지금 동작(결함 후보): 듣는 중 줄은 길 어디든 'play'가 들면 숨는다.
    // 편집은 '/edit'로 보는데 재생만 '/'가 없다. 글 id에 'play'가 들면 그 글
    // 화면에서 줄이 사라진다. 고치면 동작이 바뀌어 사용자 몫이다.
    test("지금 동작: 길에 'play'가 들면 듣는 중 줄을 숨긴다", () {
      expect(
          appShellHidesListeningBar(
              AppRoutes.communityBoardViewPathOf('displayX1')),
          isTrue);
    });

    test("'/clips/'를 글로 적지 않는다", () {
      final code = File('lib/core/app/router/app_shell.dart')
          .readAsLinesSync()
          .where((l) => !l.trimLeft().startsWith('//'))
          .join('\n');
      expect(code, isNot(contains("'/clips/'")));
      expect(code, contains(r"location.startsWith('${AppRoutes.clipsPath}/')"));
    });
  });

  group('글쓰기 화면은 셸 밖에 둔다', () {
    /// 셸 안에 있으면 아래 탭 바가 같이 보이고, 탭을 누르면 쓰던 글이
    /// 확인 없이 사라진다(DraftPopScope는 '뒤로'만 막는다). 지금은 셸 밖
    /// 단독 라우트라 괜찮은데, 옮기면 이 테스트가 깨진다(5차).
    test('게시판·질문·투표 글쓰기가 ShellRoute 바깥에 있다', () {
      final router = buildAppRouter(seenIntro: true, userProvider: _User());
      final topPaths = <String>{
        for (final r in router.configuration.routes)
          if (r is GoRoute) r.path,
      };

      expect(topPaths, contains(AppRoutes.communityBoardWritePath));
      expect(topPaths, contains(AppRoutes.communityQuestionWritePath));
      expect(topPaths, contains(AppRoutes.communityVoteWritePath));
    });
  });

  group('탭을 눌렀을 때', () {
    test('이미 그 탭 첫 화면이면 다시 그리지 않고 맨 위로만 올린다', () {
      expect(
          tabTapAction(
              index: 1, currentIndex: 1, currentPath: AppRoutes.communityPath),
          TabTapAction.reselect);
    });

    test('같은 탭이라도 하위 화면이면 첫 화면으로 간다', () {
      expect(
          tabTapAction(
              index: 1,
              currentIndex: 1,
              currentPath: '/community/notification'),
          TabTapAction.goToRoot);
      expect(
          tabTapAction(
              index: 2,
              currentIndex: 2,
              currentPath: AppRoutes.learningHubPath),
          TabTapAction.goToRoot);
    });

    test('다른 탭이면 그 탭 첫 화면으로 간다', () {
      expect(
          tabTapAction(
              index: 3, currentIndex: 2, currentPath: AppRoutes.dashboardPath),
          TabTapAction.goToRoot);
    });

    test('탭 번호마다 첫 화면이 정해져 있고 모르는 번호는 홈이다', () {
      expect(tabRootPath(0), AppRoutes.explorePath);
      expect(tabRootPath(1), AppRoutes.communityPath);
      expect(tabRootPath(2), AppRoutes.dashboardPath);
      expect(tabRootPath(3), AppRoutes.collectionPath);
      expect(tabRootPath(4), AppRoutes.morePath);
      // 탭 수와 같은 번호는 마지막 탭 다음이다. 끝 경계를 '이하'로 두면 목록
      // 밖을 읽어 넘어진다(정리 잡 반복 760).
      expect(tabRootPath(tabRootPaths.length), AppRoutes.dashboardPath);
      expect(tabRootPath(9), AppRoutes.dashboardPath);
      expect(tabRootPath(-1), AppRoutes.dashboardPath);
    });

    test('탭 첫 화면과 탭 칸 고르기가 서로 맞는다', () {
      for (var i = 0; i < tabRootPaths.length; i++) {
        expect(appShellTabIndex(tabRootPaths[i]), i, reason: tabRootPaths[i]);
      }
    });
  });
}

void _listeningBarRules() {
  group("'듣는 중' 줄을 숨기는 경로", () {
    test('플레이어와 편집 화면에서는 숨긴다', () {
      // 새 플레이어는 화면을 나가도 살아 있어 거기서도 줄이 떴다(5차 4단계).
      expect(appShellHidesListeningBar('/clips/play?clipId=3'), isTrue);
      expect(appShellHidesListeningBar('/clips/play/edit?clipId=3'), isTrue);
    });

    test('다른 곳에서는 보여 준다', () {
      expect(appShellHidesListeningBar('/collection'), isFalse);
      expect(appShellHidesListeningBar('/clips'), isFalse);
      expect(appShellHidesListeningBar('/community'), isFalse);
      expect(appShellHidesListeningBar('/more'), isFalse);
    });
  });
}
