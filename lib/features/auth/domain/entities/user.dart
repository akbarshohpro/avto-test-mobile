class User {
  final String id;
  final String username;
  final String language;

  const User({
    required this.id,
    required this.username,
    required this.language,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'language': language,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as String,
      username: json['username'] as String,
      language: json['language'] as String,
    );
  }
}
