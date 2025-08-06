class Comment {
  final int commentId;
  final int userId;
  final int movieId;
  final String content;
  final String username; // Thêm trường username

  Comment({
    required this.commentId,
    required this.userId,
    required this.movieId,
    required this.content,
    required this.username,
  });

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      commentId: json['comment_id'],
      userId: json['user_id'],
      movieId: json['movie_id'],
      content: json['content'],
      username: json['user']['username'], 
    );
  }
}