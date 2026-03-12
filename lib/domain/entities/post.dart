class Post {
  final int id;
  final String title;
  final String body;
  final List<String> tags;
  final int userId;
  final int reactions;

  const Post({
    required this.id,
    required this.title,
    required this.body,
    required this.tags,
    required this.userId,
    required this.reactions,
  });

  Post copyWith({
    int? id,
    String? title,
    String? body,
    List<String>? tags,
    int? userId,
    int? reactions,
  }) {
    return Post(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      tags: tags ?? this.tags,
      userId: userId ?? this.userId,
      reactions: reactions ?? this.reactions,
    );
  }
}
