part of 'community_provider.dart';

extension CommunityProviderComment on CommunityProvider {
  // 이미지 로직은 CommunityImageService로 이관됨

  // 특정 게시글의 댓글 목록 가져오기 (현재 로그인된 유저 ID도 받아와서 좋아요 상태 셋팅)
  Future<void> fetchComments(String postId, {String? currentUserId}) async {
    // 글을 열었다가 바로 다른 글을 열면, 늦게 끝난 앞 글의 댓글이 지금 글
    // 목록에 덧붙었다(같은 글을 두 번 부르면 댓글이 두 벌이 됐다)(5차).
    // 마지막 요청만 목록을 채운다.
    final request = ++_commentsRequest;
    bool stale() => request != _commentsRequest;

    // 가짜 글(개발 빌드 전용)은 서버를 부르지 않고 가짜 댓글을 보여준다.
    if (isFakePost(postId)) {
      _currentPostComments
        ..clear()
        ..addAll(fakeCommunityComments(postId));
      _replyingTo = null;
      _notifyListenersSafe();
      return;
    }

    _errorMessage = null;
    _currentPostComments.clear();
    _replyingTo = null;

    try {
      final comments = await _repository.getComments(postId);
      if (stale()) return;
      _currentPostComments.addAll(comments);

      await _fetchMissingUsers(
        comments.map((c) => c.authorId).whereType<String>(),
      );
      if (stale()) return;

      if (currentUserId != null) {
        final liked = await _repository.getLikedCommentIds(currentUserId);
        if (stale()) return;
        _likedCommentIds = liked;
      } else {
        _likedCommentIds.clear();
      }

      _notifyListenersSafe();
    } catch (e) {
      if (stale()) return;
      _errorMessage = communityErrorText(CommunityJob.load, e);
      _notifyListenersSafe();
    }
  }

  Future<bool> addComment(
    String postId,
    String content, {
    required String authorId,
    required String authorNickname,
    String? authorAvatarUrl,
  }) async {
    if (isFakePost(postId)) return false; // 가짜 글은 서버에 쓰지 않는다

    _errorMessage = null;
    try {
      final postIndex = _posts.indexWhere((p) => p.id == postId);
      final postType = postIndex != -1 ? _posts[postIndex].postType : boardPostType;

      final createdComment = await addCommentUseCase.execute(
        postId,
        content,
        postType: postType,
        authorId: authorId,
        authorNickname: authorNickname,
        authorAvatarUrl: authorAvatarUrl,
        replyingTo: _replyingTo,
      );

      _replyingTo = null;
      _currentPostComments = List.from(_currentPostComments)
        ..add(createdComment);

      if (postIndex != -1) {
        final p = _posts[postIndex];
        _posts[postIndex] = p.copyWith(commentCount: p.commentCount + 1);
      }

      _notifyListenersSafe();
      return true;
    } catch (e) {
      _errorMessage = communityErrorText(CommunityJob.write, e);
      _notifyListenersSafe();
      return false;
    }
  }

  /// 내 댓글의 글을 고친다(6차 반복 75, 사용자 요청).
  ///
  /// 지운 댓글은 고칠 수 없다. 고치면 '삭제된 댓글입니다' 자리에 글이
  /// 되살아나는데, 규칙은 status를 되돌리는 것을 막지 않으므로 화면에서
  /// 막는다.
  Future<bool> updateComment(
    String postId,
    String commentId,
    String content,
  ) async {
    if (isFakePost(postId)) return false; // 가짜 글은 서버에 쓰지 않는다
    final trimmed = content.trim();
    if (trimmed.isEmpty) return false;

    // 지운 댓글은 고치지 않는다. 화면 셋이 옵션 시트를 열기 전에 막고 있지만,
    // 한 곳만 잊어도 '삭제된 댓글입니다' 자리에 글이 되살아난다. 규칙은
    // status를 되돌리는 것을 막지 않는다.
    final found = _currentPostComments.indexWhere((c) => c.id == commentId);
    if (found != -1 && _currentPostComments[found].isDeleted) {
      return false;
    }

    _errorMessage = null;
    try {
      await updateCommentUseCase.execute(postId, commentId, trimmed);

      final index = _currentPostComments.indexWhere((c) => c.id == commentId);
      if (index != -1) {
        _currentPostComments = List.from(_currentPostComments)
          ..[index] = _currentPostComments[index].copyWith(content: trimmed);
      }

      _notifyListenersSafe();
      return true;
    } catch (e) {
      _errorMessage = communityErrorText(CommunityJob.edit, e);
      _notifyListenersSafe();
      return false;
    }
  }

  Future<bool> deleteComment(String postId, String commentId) async {
    if (isFakePost(postId)) return false; // 가짜 글은 서버에 쓰지 않는다

    _errorMessage = null;
    try {
      await deleteCommentUseCase.execute(postId, commentId);

      final index = _currentPostComments.indexWhere((c) => c.id == commentId);
      if (index != -1) {
        final deletedComment = _currentPostComments[index].copyWith(
          status: deletedCommentStatus,
          content: deletedCommentContent,
        );
        _currentPostComments = List.from(_currentPostComments)
          ..[index] = deletedComment;
      }

      _notifyListenersSafe();
      return true;
    } catch (e) {
      _errorMessage = communityErrorText(CommunityJob.delete, e);
      _notifyListenersSafe();
      return false;
    }
  }

  Future<void> toggleCommentLike(
      String postId, String commentId, String userId) async {
    if (isFakePost(postId)) return; // 가짜 글은 서버에 쓰지 않는다

    _errorMessage = null;
    final isLiked = _likedCommentIds.contains(commentId);
    final targetState = !isLiked;

    if (targetState) {
      _likedCommentIds.add(commentId);
    } else {
      _likedCommentIds.remove(commentId);
    }

    final commentIndex =
        _currentPostComments.indexWhere((c) => c.id == commentId);
    if (commentIndex != -1) {
      final c = _currentPostComments[commentIndex];
      _currentPostComments[commentIndex] =
          c.copyWith(likeCount: c.likeCount + (targetState ? 1 : -1));
    }
    _notifyListenersSafe();

    try {
      await toggleCommentLikeUseCase.execute(
          postId, commentId, userId, targetState);
    } catch (e) {
      if (!targetState) {
        _likedCommentIds.add(commentId);
      } else {
        _likedCommentIds.remove(commentId);
      }
      // await 사이에 fetchComments·addComment·deleteComment가 목록을 갈아끼울 수
      // 있다. 위에서 잡아 둔 commentIndex를 그대로 쓰면 되돌리기가 엉뚱한 댓글의
      // 좋아요 수를 건드린다. 다시 찾는다.
      final rollbackIndex =
          _currentPostComments.indexWhere((c) => c.id == commentId);
      if (rollbackIndex != -1) {
        final c = _currentPostComments[rollbackIndex];
        _currentPostComments[rollbackIndex] =
            c.copyWith(likeCount: c.likeCount + (!targetState ? 1 : -1));
      }
      _errorMessage = communityErrorText(CommunityJob.like, e);
      // 되돌리기만 하면 하트가 슬쩍 돌아갈 뿐이라 까닭을 알 수 없었다.
      // 글 공감과 같게 여기서 한 번 알린다(5차 383).
      showToast(_errorMessage!);
      _notifyListenersSafe();
    }
  }
}
