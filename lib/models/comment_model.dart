
class Comment {
  final int id;
  final String body;
  final int postId;
  final int userId;
  final String username;
  final String fullName;

  Comment({
    required this.id,
    required this.body,
    required this.postId,
    required this.userId,
    required this.username,
    required this.fullName,
  });

  // Mengubah JSON menjadi objek Comment
  factory Comment.fromJson(Map<String, dynamic> json) {
    final user = json['user'] ?? {};

    return Comment(
      id: json['id'] ?? 0,
      body: json['body'] ?? '',
      postId: json['postId'] ?? 0,
      userId: user['id'] ?? json['userId'] ?? 0,
      username: user['username'] ?? 'unknown',
      fullName: user['fullName'] ?? 'Pengguna',
    );
  }
}
