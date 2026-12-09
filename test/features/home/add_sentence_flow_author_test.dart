// 홈 '문장 추가'(`addSentenceFlow`)가 저장하는 작성자 이름(정리 잡 반복 866).
//
// 이 흐름을 끝까지 도는 테스트가 없었다. 그래서 작성자 이름의 `?? ''`을 `?? 'x'`로
// 바꿔도 다 통과했다 - 그러면 로그인하지 않은(이름 없는) 사람이 넣은 문장마다
// 작성자 'x'가 적힌다. 공개하면 남에게도 그 이름이 보인다.
//
// 실행: flutter test test/features/home/add_sentence_flow_author_test.dart
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/content/cloud_sentence_assist.dart';
import 'package:parrokit/core/content/my_sentence_store.dart';
import 'package:parrokit/core/state/provider/user_provider.dart';
import 'package:parrokit/data/models/user.dart';
import 'package:parrokit/features/home/dashboard/presentation/add_sentence_screen.dart';
import 'package:parrokit/features/settings/subscription/presentation/providers/subscription_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 서버에 묻지 않는 도우미. 횟수는 모른다(null)로 둔다.
class _QuietAssist extends CloudSentenceAssist {
  @override
  Future<void> refreshUsage() async {}
}

class _User extends ChangeNotifier implements UserProvider {
  _User(this.currentUser);
  @override
  final AppUser? currentUser;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    MySentenceStore.cloud = null;
  });

  Future<void> addOne(WidgetTester tester, {UserProvider? user}) async {
    final assist = _QuietAssist();
    addTearDown(assist.dispose);
    Widget app = MultiProvider(
      providers: [
        ChangeNotifierProvider<SubscriptionProvider>.value(
            value: SubscriptionProvider(firestore: FakeFirebaseFirestore())),
        ChangeNotifierProvider<CloudSentenceAssist?>.value(value: assist),
        if (user != null)
          ChangeNotifierProvider<UserProvider?>.value(value: user),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  addSentenceFlow(context, accountId: 'guest', language: '영어'),
              child: const Text('추가'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(app);
    await tester.tap(find.text('추가'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.byKey(const ValueKey('sentence-text')), 'Hello there');
    await tester.enterText(
        find.byKey(const ValueKey('sentence-translation')), '안녕');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('save-sentence')));
    await tester.pumpAndSettle();
  }

  testWidgets('이름 없는 사람이 넣은 문장은 작성자가 빈 글이다', (tester) async {
    await addOne(tester);
    final saved = (await MySentenceStore.load('guest')).single;
    expect(saved.text, 'Hello there');
    expect(saved.author, '');
  });

  testWidgets('이름이 있으면 그 이름을 작성자로 적는다', (tester) async {
    await addOne(tester,
        user: _User(const AppUser(id: 'guest', displayName: '앵무')));
    expect((await MySentenceStore.load('guest')).single.author, '앵무');
  });
}
