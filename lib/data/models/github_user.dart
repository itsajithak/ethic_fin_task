class GithubUser {
  final String login;
  final int id;
  final String avatarUrl;
  final String? name;
  final String? bio;
  final int followers;
  final int following;
  final int publicRepos;
  final String? htmlUrl;
  final String? location;
  final String? company;

  const GithubUser({
    required this.login,
    required this.id,
    required this.avatarUrl,
    this.name,
    this.bio,
    required this.followers,
    required this.following,
    required this.publicRepos,
    this.htmlUrl,
    this.location,
    this.company,
  });

  factory GithubUser.fromJson(Map<String, dynamic> json) {
    return GithubUser(
      login: json['login'] as String,
      id: json['id'] as int,
      avatarUrl: json['avatar_url'] as String? ?? '',
      name: json['name'] as String?,
      bio: json['bio'] as String?,
      followers: json['followers'] as int? ?? 0,
      following: json['following'] as int? ?? 0,
      publicRepos: json['public_repos'] as int? ?? 0,
      htmlUrl: json['html_url'] as String?,
      location: json['location'] as String?,
      company: json['company'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'login': login,
      'id': id,
      'avatar_url': avatarUrl,
      'name': name,
      'bio': bio,
      'followers': followers,
      'following': following,
      'public_repos': publicRepos,
      'html_url': htmlUrl,
      'location': location,
      'company': company,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GithubUser &&
          runtimeType == other.runtimeType &&
          login == other.login &&
          id == other.id;

  @override
  int get hashCode => login.hashCode ^ id.hashCode;
}
