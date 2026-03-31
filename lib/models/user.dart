class AppUser {
  final int id;
  final String email;
  final String displayName;
  final String? avatarUrl;

  AppUser({
    required this.id,
    required this.email,
    required this.displayName,
    this.avatarUrl,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['id'],
      email: json['email'],
      displayName: json['displayName'] ?? json['display_name'] ?? '',
      avatarUrl: json['avatarUrl'] ?? json['avatar_url'],
    );
  }
}
