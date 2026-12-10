import 'package:parrokit/features/community/shell/data/repositories/community_repository.dart';

class UpdateCommentUseCase {
  final CommunityRepository _repository;

  UpdateCommentUseCase(this._repository);

  Future<void> execute(String postId, String commentId, String content) async {
    await _repository.updateComment(postId, commentId, content);
  }
}
