// 하단 탭 번호를 한 곳에서(정리 잡 반복 288).
//
// 하단 탭을 첫 화면에서 다시 누르면 `TabReselect`가 번호를 알리고, 그 탭의 화면이 맨 위로 올린다.
// 듣는 화면마다 번호를 손으로 적었다(커뮤니티 `1`, 홈 `2`, 더보기 `4`) — 반복 288에서 `BottomTab`으로
// 모았다(값 같음). 홈(대시보드)은 사용자의 커밋 안 된 작업이 있는 파일이라 아직 `== 2` 그대로다.
//
// - `BottomTab` 번호가 탭 첫 화면 경로·하단 막대 글과 같은 차례다
// - 경로 → 탭 번호(`appShellTabIndex`)도 `BottomTab`을 쓰고 첫 화면 경로와 오간다(반복 289)
// - 다시 누르면 그 번호를 알린다
// - 커뮤니티·더보기가 번호를 손으로 적지 않는다 / 홈의 `2`는 아직 `BottomTab.home`과 같다
//
// 실행: flutter test test/core/app/bottom_tab_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/app/router/app_routes.dart';
import 'package:parrokit/core/app/router/app_shell.dart';
import 'package:parrokit/core/app/router/tab_reselect.dart';

String _code(String path) => File(path)
    .readAsLinesSync()
    .where((l) => !l.trimLeft().startsWith('//'))
    .join('\n');

void main() {
  test('번호가 탭 첫 화면 경로와 같은 차례다', () {
    expect(tabRootPaths, hasLength(5));
    expect(tabRootPaths[BottomTab.shorts], AppRoutes.explorePath);
    expect(tabRootPaths[BottomTab.community], AppRoutes.communityPath);
    expect(tabRootPaths[BottomTab.home], AppRoutes.dashboardPath);
    expect(tabRootPaths[BottomTab.collection], AppRoutes.collectionPath);
    expect(tabRootPaths[BottomTab.more], AppRoutes.morePath);
  });

  test('번호가 하단 막대 글과 같은 차례다', () {
    final bar = _code('lib/core/app/navigation/app_bottom_navbar.dart');
    final labels = [
      for (final m
          in RegExp(r"NativeGlassNavBarItem\(label: '([^']+)'").allMatches(bar))
        m.group(1)!
    ];
    expect(labels[BottomTab.shorts], '쇼츠');
    expect(labels[BottomTab.community], '커뮤니티');
    expect(labels[BottomTab.home], '홈');
    expect(labels[BottomTab.collection], '보관함');
    expect(labels[BottomTab.more], '더보기');
  });

  test('경로 → 탭 번호가 탭 첫 화면 경로와 오간다(반복 289)', () {
    for (var tab = 0; tab < tabRootPaths.length; tab++) {
      expect(appShellTabIndex(tabRootPath(tab)), tab, reason: 'tab $tab');
    }
    final code = _code('lib/core/app/router/app_shell.dart');
    final fn = code.substring(code.indexOf('int appShellTabIndex('));
    final body = fn.substring(0, fn.indexOf('\n}') + 2);
    expect(RegExp(r'return\s+\d').hasMatch(body), isFalse,
        reason: '번호를 손으로 적지 않는다');
  });

  test('다시 누르면 그 번호를 알린다', () {
    var heard = <int?>[];
    void listener() => heard.add(TabReselect.instance.lastIndex);
    TabReselect.instance.addListener(listener);
    addTearDown(() => TabReselect.instance.removeListener(listener));
    TabReselect.instance.fire(BottomTab.more);
    expect(heard, [BottomTab.more]);
  });

  test('커뮤니티·더보기가 번호를 손으로 적지 않는다', () {
    for (final (path, name) in [
      (
        'lib/features/community/shell/presentation/community_shell_screen.dart',
        'community'
      ),
      ('lib/features/settings/more/presentation/more_screen.dart', 'more'),
    ]) {
      final code = _code(path);
      expect(RegExp(r'lastIndex\s*[!=]=\s*\d').hasMatch(code), isFalse,
          reason: path);
      expect(code, contains('BottomTab.$name'), reason: path);
    }
  });

  test('지금 동작: 홈은 아직 2로 적혀 있고, 그 값이 BottomTab.home과 같다', () {
    final code = _code(
        'lib/features/home/dashboard/presentation/character_dashboard_screen.dart');
    expect(code, contains('TabReselect.instance.lastIndex == 2'));
    expect(BottomTab.home, 2);
  });
}
