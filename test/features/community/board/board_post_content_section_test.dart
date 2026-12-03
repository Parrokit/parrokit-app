// 게시판 글 보기의 본문 칸(정리 잡 반복 424).
//
// 제목·본문·사진 줄·태그를 그린다. 본문에 남은 옛 사진 표기(`![..](..)`)는
// 글에서 빼고, 사진은 `hasImage`가 켜졌을 때만 줄로 보인다(올리기·고치기·
// 서버가 모두 `imageUrls`로 켠다 - 반복 422에서 쟀다). 커버리지 37%였다.
//
// 실행: flutter test test/features/community/board/board_post_content_section_test.dart
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parrokit/core/shared/theme/app_theme.dart';
import 'package:parrokit/data/models/post.dart';
import 'package:parrokit/features/community/board/presentation/widgets/board_post_content_section.dart';

Post _post({
  String content = '본문',
  bool hasImage = false,
  List<String> imageUrls = const [],
  List<String> tags = const [],
}) =>
    Post(
      id: 'p1',
      postType: boardPostType,
      category: '자유',
      title: '제목',
      content: content,
      snippet: content,
      authorId: 'u1',
      authorNickname: '앵무',
      hasImage: hasImage,
      imageUrls: imageUrls,
      tags: tags,
    );

void main() {
  Future<void> pump(WidgetTester tester, Post post) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light,
      home: Scaffold(
        body: SingleChildScrollView(child: BoardPostContentSection(post: post)),
      ),
    ));
  }

  testWidgets('제목과 본문을 적고, 본문의 옛 사진 표기는 빼고 다듬는다', (tester) async {
    await pump(
        tester,
        _post(
            content:
                '  첫 줄 ![사진](https://x/a.png)\n둘째 줄 ![](https://x/b.png)  '));
    expect(find.text('제목'), findsOneWidget);
    expect(find.text('첫 줄 \n둘째 줄'), findsOneWidget);
    expect(find.textContaining('!['), findsNothing);
  });

  testWidgets('사진이 있다고 켜져 있으면 사진마다 하나씩 줄로 보인다', (tester) async {
    await pump(
        tester,
        _post(
            hasImage: true,
            imageUrls: const ['https://x/a.png', 'https://x/b.png']));
    final images =
        tester.widgetList<CachedNetworkImage>(find.byType(CachedNetworkImage));
    expect(
        images.map((i) => i.imageUrl), ['https://x/a.png', 'https://x/b.png']);
  });

  testWidgets('켜져 있지 않거나 주소가 없으면 사진 줄이 없다', (tester) async {
    await pump(tester, _post(imageUrls: const ['https://x/a.png']));
    expect(find.byType(CachedNetworkImage), findsNothing);

    await pump(tester, _post(hasImage: true));
    expect(find.byType(CachedNetworkImage), findsNothing);
    expect(find.byType(ListView), findsNothing);
  });

  testWidgets('태그는 #을 붙여 하나씩, 없으면 아무것도', (tester) async {
    await pump(tester, _post(tags: const ['쉐도잉', '미드']));
    expect(find.text('#쉐도잉'), findsOneWidget);
    expect(find.text('#미드'), findsOneWidget);

    await pump(tester, _post());
    expect(find.textContaining('#'), findsNothing);
  });
}
