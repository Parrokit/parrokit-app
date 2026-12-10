// 차단 목록의 사진과 당겨서 새로 읽기(정리 잡 반복 518).
//
// 차단·풀기와 이름은 `blocked_users_actions_test`가 본다. 남은 것: 사진이
// 있으면 그 사진을, 없거나 빈 글이면 사람 그림을 둔다(둘 다 두면 사진 위에
// 그림이 겹친다). 목록을 당기면 차단 목록을 다시 읽는다.
//
// 실행: flutter test test/features/community/block/blocked_users_list_test.dart
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/infrastructure/services/firebase/firebase_user_service.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/core/state/provider/user_provider.dart';
import 'package:parrokit/data/models/user.dart';
import 'package:parrokit/features/community/block/domain/entities/blocked_user.dart';
import 'package:parrokit/features/community/block/presentation/blocked_users_screen.dart';
import 'package:parrokit/features/community/block/presentation/providers/block_provider.dart';
import 'package:parrokit/features/community/shell/data/repositories/community_repository.dart';
import 'package:parrokit/features/community/shell/presentation/providers/community_provider.dart';
import 'package:provider/provider.dart';

class _User extends ChangeNotifier implements UserProvider {
  @override
  AppUser? get currentUser => const AppUser(id: 'me', displayName: '앵무');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Blocks extends ChangeNotifier implements BlockProvider {
  _Blocks(this.list);
  final List<BlockedUser> list;
  int loads = 0;

  @override
  List<BlockedUser> get blockedUsers => list;
  @override
  bool get isLoading => false;
  @override
  String? get errorMessage => null;
  @override
  Future<void> loadBlockedUsers() async => loads++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  Future<_Blocks> open(WidgetTester tester, List<BlockedUser> list) async {
    final blocks = _Blocks(list);
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider<UserProvider>.value(value: _User()),
        ChangeNotifierProvider<BlockProvider>.value(value: blocks),
        ChangeNotifierProvider<CommunityProvider>.value(
            value: CommunityProvider(
          repository: CommunityRepository(firestore: FakeFirebaseFirestore()),
          userService: FirebaseUserService(firestore: FakeFirebaseFirestore()),
        )),
      ],
      child:
          MaterialApp(theme: AppTheme.light, home: const BlockedUsersScreen()),
    ));
    await tester.pump();
    return blocks;
  }

  CircleAvatar avatarOf(WidgetTester tester, String name) =>
      tester.widget<CircleAvatar>(find.descendant(
          of: find.ancestor(
              of: find.text(name), matching: find.byType(ListTile)),
          matching: find.byType(CircleAvatar)));

  testWidgets('사진이 있으면 그 사진만, 없거나 빈 글이면 사람 그림만', (tester) async {
    await open(tester, const [
      BlockedUser(id: 'a', displayName: '사진있음', photoUrl: 'https://x/a.png'),
      BlockedUser(id: 'b', displayName: '빈사진', photoUrl: ''),
      BlockedUser(id: 'c', displayName: '사진없음'),
    ]);
    final withPhoto = avatarOf(tester, '사진있음');
    expect((withPhoto.backgroundImage as NetworkImage).url, 'https://x/a.png');
    expect(withPhoto.child, isNull, reason: '사진 위에 그림을 겹치지 않는다');

    for (final name in ['빈사진', '사진없음']) {
      final avatar = avatarOf(tester, name);
      expect(avatar.backgroundImage, isNull, reason: name);
      expect((avatar.child as Icon).icon, Icons.person, reason: name);
    }
    // 테스트에서는 네트워크가 400을 돌려준다. 사진을 받으러 갔다는 흔적이라
    // 여기서 받아 둔다(안 받으면 테스트 실패로 남는다).
    await tester.pump();
    expect(tester.takeException(), isA<NetworkImageLoadException>());
  });

  testWidgets('목록을 당기면 차단 목록을 다시 읽는다', (tester) async {
    final blocks =
        await open(tester, const [BlockedUser(id: 'a', displayName: '참새')]);
    expect(blocks.loads, 1);
    await tester.fling(find.text('참새'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(blocks.loads, 2);
  });
}
