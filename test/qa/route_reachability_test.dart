// 라우터에 달린 화면마다 앱 안에 **보내는 곳**이 있나(정리 잡 반복 378).
//
// 2026-11-17에 보관함 클립 탭을 새 화면으로 고정하면서 예전 화면으로 보내던
// 한 줄(`pushNamed(AppRoutes.clipDiscover)`)이 지워졌다. 길은 라우터에 그대로
// 남아서 analyze도 테스트도 조용했고, 그 화면에서만 갈 수 있던 화면들까지
// 스물일곱 파일이 아무도 못 가는 채로 남았다. 반복 375는 그런 줄 모르고
// 그 화면을 테스트로 묶었다.
//
// 여기서는 '길이 끊긴 화면'을 재서 **지금 아는 것만** 적어 둔다. 새로 끊기면
// 깨지고(보내는 곳을 실수로 지웠거나, 화면을 치울 때가 됐거나), 적힌 것이
// 되살아나거나 지워져도 깨진다(목록에서 뺀다). 지울지는 사용자가 정한다.
//
// 재는 법: `GoRoute`마다 그 길의 이름·주소(`AppRoutes.x`)나 그것으로 만든
// 주소 함수를 쓰는 곳을 찾는다. 견주기만 하는 것(`location == …`)과 라우터가
// 길을 다는 줄은 보내는 곳이 아니다. **끊긴 화면 안에서만 보내는 것도 아니다**
// — 그래서 끊긴 것이 더 안 나올 때까지 되풀이한다.
//
// 실행: flutter test test/qa/route_reachability_test.dart
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _routesFile = 'lib/core/app/router/app_routes.dart';
const _routerFile = 'lib/core/app/router/app_router.dart';
const _mainFile = 'lib/main.dart';

class _Route {
  _Route(this.pathConst, this.nameConst, this.screens);

  final String pathConst;
  final String? nameConst;

  /// 이 길이 그리는 화면 클래스.
  final Set<String> screens;

  String get label => nameConst ?? pathConst;
}

class _Reach {
  _Reach(this.deadRoutes, this.deadOnlyFiles);

  /// 앱에서 보내는 곳이 없는 길.
  final Set<String> deadRoutes;

  /// 그 길로만 살아 있는 파일.
  final Set<String> deadOnlyFiles;
}

Map<String, String> _readLib() => {
      for (final entity in Directory('lib').listSync(recursive: true))
        if (entity is File && entity.path.endsWith('.dart'))
          entity.path: entity.readAsStringSync(),
    };

String _withoutComments(String source) => source
    .split('\n')
    .where((line) => !line.trimLeft().startsWith('//'))
    .join('\n');

/// `AppRoutes`의 값·함수와 그 정의.
Map<String, String> _members(String routesCode) => {
      for (final m
          in RegExp(r'static (?:const|String)\s+(\w+)[^;]*;', dotAll: true)
              .allMatches(routesCode))
        m.group(1)!: m.group(0)!,
    };

/// [body] 안에서 [name]을 값으로 쓰나(따옴표 안의 글자는 `$name`일 때만).
bool _mentions(String body, String name) {
  if (RegExp(r'\$\{?' + name + r'\b').hasMatch(body)) return true;
  final outsideQuotes = body.replaceAll(RegExp(r"'[^']*'"), "''");
  return RegExp(r'(?<![\w.])' + name + r'\b').hasMatch(outsideQuotes);
}

_Reach _measure(Map<String, String> sources) {
  final code = {
    for (final e in sources.entries) e.key: _withoutComments(e.value)
  };
  final members = _members(code[_routesFile]!);

  // 주소 함수는 제가 쓰는 값의 길로 보내는 것이다.
  final direct = <String, Set<String>>{
    for (final e in members.entries)
      e.key: {
        for (final other in members.keys)
          if (other != e.key &&
              _mentions(e.value.substring(e.value.indexOf('=') + 1), other))
            other,
      },
  };
  Set<String> reaches(String name, [Set<String>? seen]) {
    seen ??= {};
    if (!seen.add(name)) return seen;
    for (final next in direct[name] ?? const <String>{}) {
      reaches(next, seen);
    }
    return seen;
  }

  final routes = <_Route>[];
  for (final block in code[_routerFile]!.split('GoRoute(').skip(1)) {
    final path = RegExp(r'path:\s*AppRoutes\.(\w+)').firstMatch(block);
    if (path == null) continue;
    routes.add(_Route(
      path.group(1)!,
      RegExp(r'name:\s*AppRoutes\.(\w+)').firstMatch(block)?.group(1),
      {
        for (final m
            in RegExp(r'\b([A-Z]\w*(?:Screen|Page))\(').allMatches(block))
          m.group(1)!,
      },
    ));
  }

  final classFile = <String, String>{};
  for (final e in code.entries) {
    for (final m
        in RegExp(r'^class (\w+)', multiLine: true).allMatches(e.value)) {
      classFile.putIfAbsent(m.group(1)!, () => e.key);
    }
  }
  Set<String> screenFiles(_Route route) => {
        for (final screen in route.screens)
          if (classFile[screen] case final file?) file,
      };

  final imports = <String, Set<String>>{};
  for (final e in sources.entries) {
    final out = <String>{};
    for (final m
        in RegExp(r"^\s*(?:import|export|part)\s+'([^']+)'", multiLine: true)
            .allMatches(e.value)) {
      final uri = m.group(1)!;
      final String target;
      if (uri.startsWith('package:parrokit/')) {
        target = 'lib/${uri.substring('package:parrokit/'.length)}';
      } else if (uri.contains(':')) {
        continue;
      } else {
        target = Uri.parse(e.key).resolve(uri).path;
      }
      if (sources.containsKey(target)) out.add(target);
    }
    imports[e.key] = out;
  }

  /// 그 파일이 보내는 길(값 이름).
  Set<String> sends(String file) {
    final out = <String>{};
    for (final line in code[file]!.split('\n')) {
      // 라우터가 길을 다는 줄.
      if (file == _routerFile &&
          RegExp(r'^\s*(path|name):\s*AppRoutes\.\w+,?\s*$').hasMatch(line)) {
        continue;
      }
      for (final m in RegExp(r'AppRoutes\.(\w+)').allMatches(line)) {
        final before = line.substring(0, m.start);
        final after = line.substring(m.end);
        // 견주기만 하는 것은 보내는 것이 아니다.
        if (RegExp(r'(==|!=)\s*$').hasMatch(before) ||
            RegExp(r'^\s*(==|!=)').hasMatch(after) ||
            RegExp(r'startsWith\([^)]*$').hasMatch(before)) {
          continue;
        }
        out.addAll(reaches(m.group(1)!));
      }
    }
    return out;
  }

  final sendsOf = {
    for (final file in sources.keys)
      if (file != _routesFile) file: sends(file),
  };

  Set<String> reachable(bool Function(String from, String to) follows) {
    final seen = <String>{};
    final stack = [_mainFile];
    while (stack.isNotEmpty) {
      final file = stack.removeLast();
      if (!seen.add(file)) continue;
      for (final next in imports[file] ?? const <String>{}) {
        if (follows(file, next)) stack.add(next);
      }
    }
    return seen;
  }

  final allScreenFiles = {for (final r in routes) ...screenFiles(r)};
  var live = routes.toSet();
  late Set<String> liveFiles;
  while (true) {
    final liveScreenFiles = {for (final r in live) ...screenFiles(r)};
    // 라우터가 화면 파일을 끌어오는 것은 그 길이 살아 있을 때만 친다.
    liveFiles = reachable((from, to) =>
        from != _routerFile ||
        !allScreenFiles.contains(to) ||
        liveScreenFiles.contains(to));
    final sent = {
      for (final file in liveFiles) ...?sendsOf[file],
    };
    final next = {
      for (final r in live)
        if (sent.contains(r.pathConst) || sent.contains(r.nameConst)) r,
    };
    if (next.length == live.length) break;
    live = next;
  }

  return _Reach(
    {
      for (final r in routes)
        if (!live.contains(r)) r.label,
    },
    reachable((_, __) => true).difference(liveFiles),
  );
}

/// 지금 아는 '길이 끊긴 화면'. 지울지는 사용자가 정한다(반복 377·378).
const _knownDeadRoutes = {
  // 예전 보관함: 보내던 한 줄이 2026-11-17(2d63121d)에 지워졌다.
  'clipDiscover',
  // 아래 셋은 위 화면에서만 보낸다.
  'collectionClip',
  'recents',
  'contentStudioBridge',
  // 제작 화면의 탭을 바로 여는 주소. 보내는 곳이 없다(탭은 ?tab= 으로 연다).
  'contentStudioCaptioning',
  'contentStudioTts',
  'contentStudioVideo',
};

const _knownDeadOnlyFiles = {
  'lib/features/collection/library/domain/library_mode.dart',
  'lib/features/collection/library/presentation/clip_discover_screen.dart',
  'lib/features/collection/library/presentation/library_screen.dart',
  'lib/features/collection/library/presentation/sections/library_folder_section.dart',
  'lib/features/collection/library/presentation/sections/library_tag_section.dart',
  'lib/features/collection/library/presentation/widgets/bookmark_tabs.dart',
  'lib/features/collection/library/presentation/widgets/breadcrumb_bar.dart',
  'lib/features/collection/library/presentation/widgets/folder_card.dart',
  'lib/features/collection/library/presentation/widgets/folder_grid.dart',
  'lib/features/collection/library/presentation/widgets/group_collection_manager_modal.dart',
  'lib/features/collection/library/presentation/widgets/storage_scope_tabs.dart',
  'lib/features/content-studio/hub/presentation/content_studio_bridge_screen.dart',
  'lib/features/home/dashboard/presentation/sections/collections_section.dart',
  'lib/features/home/dashboard/presentation/sections/continue_watching_section.dart',
  'lib/features/home/dashboard/presentation/sections/hero_section.dart',
  'lib/features/home/dashboard/presentation/sections/random_subtitle_section.dart',
  'lib/features/home/dashboard/presentation/widgets/clip_thumbnail_card.dart',
  'lib/features/home/dashboard/presentation/widgets/collection_card.dart',
  'lib/features/home/dashboard/presentation/widgets/empty_card.dart',
  'lib/features/home/dashboard/presentation/widgets/hero_card.dart',
  'lib/features/home/dashboard/presentation/widgets/more_card.dart',
  'lib/features/home/dashboard/presentation/widgets/section_header.dart',
  'lib/features/home/dashboard/presentation/widgets/subtitle_tile.dart',
  'lib/features/home/recent/presentation/recent_screen.dart',
  'lib/features/home/recent/presentation/widgets/empty_recent_view.dart',
  'lib/features/home/recent/presentation/widgets/recent_clip_card.dart',
  'lib/features/home/recent/presentation/widgets/recent_list_skeleton.dart',
};

/// 어디서도 안 쓰는 `AppRoutes` 값(길도 안 달렸다). 지울 후보.
const _knownUnusedRouteValues = {
  'recom',
  'recomResult',
  'intro',
  'payment',
  'paymentSuccess',
  'paymentFail',
  'paymentPath',
  'paymentSuccessPath',
  'paymentFailPath',
};

/// ClipProvider(와 그 믹스인)에서 **끊긴 화면만 쓰는** 공개 멤버(반복 396).
/// 지울 후보 — 승인 필요. 다른 곳에서 쓰게 되면 목록에서 뺀다.
const _knownDeadOnlyClipProviderMembers = {
  'activeStorageMode',
  'backToGroups',
  'countClipsInCollection',
  'createGroup',
  'deleteCollectionById',
  'distinctTags',
  'isNameExists',
  'openCollectionMenu',
  'renameCollection',
  'renameGroup',
  'selectGroup',
  'toggleClipSelection',
  'updateCollectionsForGroup',
  'updateGroupsForCollection',
};

const _clipProviderFiles = [
  'lib/core/state/provider/clip_provider.dart',
  'lib/core/state/provider/mixins/',
];

bool _isClipProviderFile(String path) =>
    _clipProviderFiles.any((owner) => path.startsWith(owner));

/// [members] 가운데 [sources]의 갈 수 있는 파일에서는 안 쓰고 끊긴 파일에서만
/// 쓰는 것.
Set<String> _deadOnlyMembers(
    Map<String, String> sources, Set<String> deadFiles) {
  final code = {
    for (final e in sources.entries) e.key: _withoutComments(e.value)
  };
  final members = <String>{};
  final declaration = RegExp(
      r'^\s{2}(?:@override\s*)?(?:Future<[^>]*>|void|bool|int|String\??|List<[^>]*>|Set<[^>]*>|Map<[^>]*>|[A-Z]\w*\??)\s+(?:get\s+)?([a-z]\w+)\s*(?:\(|=>|\{|;)',
      multiLine: true);
  for (final e in code.entries) {
    if (!_isClipProviderFile(e.key)) continue;
    for (final m in declaration.allMatches(e.value)) {
      members.add(m.group(1)!);
    }
  }
  return {
    for (final member in members)
      if (_usedOnlyIn(code, member, deadFiles)) member,
  };
}

bool _usedOnlyIn(
    Map<String, String> code, String member, Set<String> deadFiles) {
  final use = RegExp(r'\.' + member + r'\b');
  var inDead = false;
  for (final e in code.entries) {
    if (_isClipProviderFile(e.key) || !use.hasMatch(e.value)) continue;
    if (!deadFiles.contains(e.key)) return false;
    inDead = true;
  }
  return inDead;
}

void main() {
  final sources = _readLib();

  group('지금 lib', () {
    final reach = _measure(sources);

    test('길이 끊긴 화면은 알고 있는 것뿐이다', () {
      expect(reach.deadRoutes, _knownDeadRoutes,
          reason: '새로 나왔으면 그 화면으로 보내는 곳이 사라진 것이다 — 되살리거나, '
              '치울 화면이면 여기 적고 사용자에게 알린다. 적힌 것이 빠졌으면 목록에서 뺀다.');
    });

    test('끊긴 길로만 살아 있는 파일도 알고 있는 것뿐이다', () {
      expect(reach.deadOnlyFiles, _knownDeadOnlyFiles,
          reason: '이 파일들은 앱에서 아무도 못 간다. 여기를 테스트로 묶는 것은 헛일이다.');
    });

    test('안 쓰는 AppRoutes 값은 알고 있는 것뿐이다', () {
      final routesCode = _withoutComments(sources[_routesFile]!);
      final members = _members(routesCode);
      final elsewhere = [
        for (final e in sources.entries)
          if (e.key != _routesFile) e.value,
        for (final entity in Directory('test').listSync(recursive: true))
          if (entity is File && entity.path.endsWith('.dart'))
            entity.readAsStringSync(),
      ].join('\n');
      final unused = {
        for (final name in members.keys)
          if (!RegExp('AppRoutes\\.$name\\b').hasMatch(elsewhere) &&
              !members.entries.any((other) =>
                  other.key != name &&
                  _mentions(other.value.substring(other.value.indexOf('=') + 1),
                      name)))
            name,
      };
      expect(unused, _knownUnusedRouteValues);
    });
  });

  // 끊긴 화면을 지우면 함께 지울 수 있는 것(반복 396).
  group('끊긴 화면만 쓰는 것', () {
    test('ClipProvider에서 끊긴 화면만 쓰는 멤버는 알고 있는 것뿐이다', () {
      final reach = _measure(sources);
      expect(_deadOnlyMembers(sources, reach.deadOnlyFiles),
          _knownDeadOnlyClipProviderMembers);
    });

    // 앱 셸의 '고른 클립 백업·지우기' 줄은 openCollectionMenu로만 열린다.
    test('고른 클립 줄(앱 셸)을 여는 곳은 끊긴 화면뿐이다', () {
      final reach = _measure(sources);
      final openers = [
        for (final e in sources.entries)
          if (!_isClipProviderFile(e.key) &&
              _withoutComments(e.value).contains('.openCollectionMenu('))
            e.key,
      ];
      expect(openers, isNotEmpty);
      expect(openers.where((f) => !reach.deadOnlyFiles.contains(f)), isEmpty,
          reason: '갈 수 있는 화면이 이 줄을 열면 셸의 고른 클립 줄이 살아난다 — '
              '목록에서 openCollectionMenu를 뺀다');
      expect(sources['lib/core/app/router/app_shell.dart'],
          contains('clipProvider.isCollectionMenuOpen'));
    });

    test('재는 법: 갈 수 있는 화면이 쓰기 시작하면 목록에서 빠진다', () {
      const live =
          'lib/features/collection/library/presentation/clip_library_home.dart';
      final changed = {
        ...sources,
        live: '${sources[live]!}\nvoid _probe(c) => c.renameGroup(1, "x");\n',
      };
      final reach = _measure(changed);
      final members = _deadOnlyMembers(changed, reach.deadOnlyFiles);
      expect(members, isNot(contains('renameGroup')));
      expect(members, contains('createGroup'));
    });
  });

  // 재는 법이 맞는지: lib를 메모리에서만 바꿔 다시 잰다.
  group('재는 법', () {
    Map<String, String> changed(
            String file, String Function(String source) edit) =>
        {...sources, file: edit(sources[file]!)};

    test('보내는 곳을 지우면 그 길이 끊긴 것으로 나온다', () {
      const file =
          'lib/features/settings/more/presentation/sections/account_section.dart';
      expect(sources[file], contains('AppRoutes.profileEdit'));

      final reach = _measure(
          changed(file, (s) => s.replaceAll('AppRoutes.profileEdit', "'어딘가'")));

      expect(reach.deadRoutes, contains('profileEdit'));
      expect(
          reach.deadOnlyFiles.where((f) => f.contains('profile')), isNotEmpty,
          reason: '그 화면 파일도 못 가는 파일로 나온다');
    });

    // '최근 본 클립' 길을 적은 곳은 둘이다: 끊긴 화면이 보내는 줄과, 탭 바를
    // 숨길지 가리느라 주소를 견주는 줄. 하나씩 없애고 본다.
    const discover =
        'lib/features/collection/library/presentation/clip_discover_screen.dart';
    const shell = 'lib/core/app/router/app_shell.dart';
    const sendsToRecents = 'context.push(AppRoutes.recentsPath)';
    const comparesRecents = 'location == AppRoutes.recentsPath';

    test('끊긴 화면 안에서만 보내는 것은 보내는 곳으로 치지 않는다', () {
      expect(sources[discover], contains(sendsToRecents));
      final reach = _measure(changed(
          shell, (s) => s.replaceAll(comparesRecents, 'location.isEmpty')));

      expect(reach.deadRoutes, contains('recents'));
    });

    test('견주기만 하는 것은 보내는 곳이 아니다', () {
      expect(sources[shell], contains(comparesRecents));
      final reach = _measure(
          changed(discover, (s) => s.replaceAll(sendsToRecents, 'null')));

      expect(reach.deadRoutes, contains('recents'));
    });

    test('갈 수 있는 화면에 보내는 곳이 생기면 살아난다', () {
      const file = 'lib/features/settings/more/presentation/more_screen.dart';
      final reach = _measure(changed(
          file,
          (s) =>
              '$s\nvoid openRecents(c) => c.push(AppRoutes.recentsPath);\n'));

      expect(reach.deadRoutes, isNot(contains('recents')));
      expect(reach.deadRoutes, contains('clipDiscover'));
      expect(
          reach.deadOnlyFiles,
          isNot(contains(
              'lib/features/home/recent/presentation/recent_screen.dart')));
    });

    test('주소 함수로 보내는 것도 보내는 곳이다', () {
      // 질문 글 화면은 값이 아니라 `communityQuestionViewPathOf(id)`와
      // 그것을 부르는 `communityViewPathOf(종류, id)`로만 보낸다.
      final direct = RegExp(r'AppRoutes\.communityQuestionView(Path)?\b');
      expect([
        for (final e in sources.entries)
          if (e.key != _routesFile && direct.hasMatch(e.value)) e.key,
      ], [
        _routerFile
      ], reason: '값을 직접 쓰는 곳은 라우터뿐이다');
      expect(_measure(sources).deadRoutes,
          isNot(contains('communityQuestionView')));

      // 그 함수 둘을 부르는 곳을 없애면 끊긴다.
      final calls = RegExp(
          r'AppRoutes\.(communityQuestionViewPathOf|communityViewPathOf)\(');
      final without = {
        for (final e in sources.entries)
          e.key: e.key == _routesFile
              ? e.value
              : e.value.replaceAll(calls, 'somewhere('),
      };
      expect(_measure(without).deadRoutes, contains('communityQuestionView'));
    });
  });
}
