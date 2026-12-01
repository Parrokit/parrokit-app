// 게시판 글은 게시판 종류로 저장된다(정리 잡 반복 152).
//
// 게시판 쓰기 화면은 `addPost`에 **종류를 넘기지 않는다**. provider의 기본값과
// usecase의 기본값 **둘이 맞아야** 게시판 글로 저장된다. 한쪽이 바뀌면 새로
// 쓰는 게시판 글이 전부 다른 종류로 쌓여 게시판에 안 나온다 - 서버에 그대로
// 남으므로 앱을 고쳐도 이미 올라간 글은 안 돌아온다.
//
// 그래서 글을 읽어 보는 대신, 가짜 Firestore에 **실제로 저장해** 본다.
import 'dart:io';

import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/infrastructure/services/firebase/firebase_user_service.dart';
import 'package:parrokit/data/models/post.dart';
import 'package:parrokit/features/community/shell/data/repositories/community_repository.dart';
import 'package:parrokit/features/community/shell/presentation/providers/community_provider.dart';

void main() {
  test('종류를 안 넘기면 게시판 글로 저장된다', () async {
    final firestore = FakeFirebaseFirestore();
    final provider = CommunityProvider(
      repository: CommunityRepository(firestore: firestore),
      userService: FirebaseUserService(firestore: firestore),
    );

    // 게시판 쓰기 화면이 부르는 꼴 그대로(종류 없음).
    final ok = await provider.addPost(
      '제목',
      '내용',
      '자유',
      authorId: 'u1',
      authorNickname: '나',
    );
    expect(ok, isTrue);

    final docs = (await firestore.collection('posts').get()).docs;
    expect(docs, hasLength(1));
    // 서버에 쌓이는 글자 그대로. 게시판 목록이 이 글자로 거른다.
    expect(docs.single.data()[postTypeField], 'board');
    expect(docs.single.data()[postTypeField], boardPostType);
  });

  test('게시판 쓰기 화면은 종류를 넘기지 않는다', () {
    // 넘기기 시작하면 위 검사가 기본값을 지키는 이유가 사라진다. 그때는 이
    // 검사를 지우고 넘기는 값을 본다.
    final screen = File(
            'lib/features/community/board/presentation/board_write_screen.dart')
        .readAsStringSync();
    final call = screen.substring(screen.indexOf('provider.addPost('));
    final args = call.substring(0, call.indexOf(');'));
    expect(args.contains('postType:'), isFalse);
  });
}
