import 'package:taghyeer_task/domain/entities/post.dart';

class PostModel extends Post {
  const PostModel({
    required super.id,
    required super.title,
    required super.body,
    required super.tags,
    required super.userId,
    required super.reactions,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    // Handle reactions - can be int or Map with likes/dislikes
    int reactionsCount = 0;
    final reactionsData = json['reactions'];
    if (reactionsData is int) {
      reactionsCount = reactionsData;
    } else if (reactionsData is Map<String, dynamic>) {
      reactionsCount =
          (reactionsData['likes'] ?? 0) + (reactionsData['dislikes'] ?? 0);
    }

    return PostModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      userId: json['userId'] ?? 0,
      reactions: reactionsCount,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      'tags': tags,
      'userId': userId,
      'reactions': reactions,
    };
  }

  factory PostModel.fromEntity(Post post) {
    return PostModel(
      id: post.id,
      title: post.title,
      body: post.body,
      tags: post.tags,
      userId: post.userId,
      reactions: post.reactions,
    );
  }
}
