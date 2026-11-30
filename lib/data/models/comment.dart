// lib/data/models/comment.dart

/// 지운 댓글 자리에 **서버에 적어 두는** 글.
///
/// 댓글은 지우지 않고 `status`만 'deleted'로 바꾸고 이 글을 넣는다
/// (`firestore.rules`가 댓글 delete를 막는다). 전에는 이 글이 세 곳에
/// 손으로 적혀 있었다 - 서버에 쓰는 자리, 지운 직후 목록을 고치는 자리,
/// 가짜 글. 한 곳만 다듬으면 **지운 직후와 다시 읽은 뒤가 달라진다.**
///
/// 화면에 보이는 글은 이것이 아니라 `deletedCommentText`다. 화면은
/// `status == 'deleted'`만 보고 그 말을 쓴다. 이 글은 **이미 서버에 쌓여
/// 있는 값**이므로 바꾸면 옛 댓글과 어긋난다.
const String deletedCommentContent = '이 댓글은 삭제된 댓글입니다.';

class Comment {
  final String id;
  final String authorId;
  final String authorNickname;
  final String? authorAvatarUrl;
  final String content;
  final String? parentId;
  final String? replyToNickname;
  final String postId;
  final String postType;
  final int likeCount;
  final String status;
  final bool isAccepted;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Comment({
    required this.id,
    required this.authorId,
    required this.authorNickname,
    this.authorAvatarUrl,
    required this.content,
    this.parentId,
    this.replyToNickname,
    this.postId = '',
    this.postType = 'board',
    this.likeCount = 0,
    this.status = 'active',
    this.isAccepted = false,
    this.createdAt,
    this.updatedAt,
  });

  Comment copyWith({
    String? id,
    String? authorId,
    String? authorNickname,
    String? authorAvatarUrl,
    bool clearAuthorAvatarUrl = false,
    String? content,
    String? parentId,
    bool clearParentId = false,
    String? replyToNickname,
    bool clearReplyToNickname = false,
    String? postId,
    String? postType,
    int? likeCount,
    String? status,
    bool? isAccepted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Comment(
      id: id ?? this.id,
      authorId: authorId ?? this.authorId,
      authorNickname: authorNickname ?? this.authorNickname,
      authorAvatarUrl: clearAuthorAvatarUrl
          ? null
          : (authorAvatarUrl ?? this.authorAvatarUrl),
      content: content ?? this.content,
      parentId: clearParentId ? null : (parentId ?? this.parentId),
      replyToNickname: clearReplyToNickname
          ? null
          : (replyToNickname ?? this.replyToNickname),
      postId: postId ?? this.postId,
      postType: postType ?? this.postType,
      likeCount: likeCount ?? this.likeCount,
      status: status ?? this.status,
      isAccepted: isAccepted ?? this.isAccepted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      id: json['id'] as String? ?? '',
      authorId: json['authorId'] as String? ?? '',
      authorNickname: json['authorNickname'] as String? ?? '',
      authorAvatarUrl: json['authorAvatarUrl'] as String?,
      content: json['content'] as String? ?? '',
      parentId: json['parentId'] as String?,
      replyToNickname: json['replyToNickname'] as String?,
      postId: json['postId'] as String? ?? '',
      postType: json['postType'] as String? ?? 'board',
      likeCount: (json['likeCount'] as num?)?.toInt() ?? 0,
      status: json['status'] as String? ?? 'active',
      isAccepted: json['isAccepted'] as bool? ?? false,
      createdAt: _parseDateTime(json['createdAt']),
      updatedAt: _parseDateTime(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'authorId': authorId,
      'authorNickname': authorNickname,
      'authorAvatarUrl': authorAvatarUrl,
      'content': content,
      'parentId': parentId,
      'replyToNickname': replyToNickname,
      'postId': postId,
      'postType': postType,
      'likeCount': likeCount,
      'status': status,
      'isAccepted': isAccepted,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    if (value is num) return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    return null;
  }
}
