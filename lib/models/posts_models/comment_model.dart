import '../../server_config.dart';

class CommentModel {
  String id;
  String content;
  int likesCount;
  DateTime createdAt;
  CommentUser user;

  CommentModel({
    required this.id,
    required this.content,
    required this.likesCount,
    required this.createdAt,
    required this.user,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: json['_id'] ?? '',
      content: json['content'] ?? '',
      likesCount: json['likes_count'] ?? 0,
      createdAt: DateTime.parse(json['created_at']),
      user: CommentUser.fromJson(json['user'] ?? {}),
    );
  }
}

class CommentUser {
  final String id;
  final String fullName;
  final String? profilePhoto;
  final bool isVerified;

  CommentUser({
    required this.id,
    required this.fullName,
    this.profilePhoto,
    required this.isVerified,
  });

  factory CommentUser.fromJson(Map<String, dynamic> json) {
    return CommentUser(
      id: json['_id'] ?? '',
      fullName: json['full_name'] ?? '',
      profilePhoto: ServerConfig.fixUrl(json['profile_photo']),
      isVerified: json['is_verified'] ?? false,
    );
  }
}
