class GithubRepo {
  final String name;
  final String? description;
  final int stargazersCount;
  final String? language;
  final DateTime updatedAt;
  final String? htmlUrl;
  final int forksCount;

  const GithubRepo({
    required this.name,
    this.description,
    required this.stargazersCount,
    this.language,
    required this.updatedAt,
    this.htmlUrl,
    required this.forksCount,
  });

  factory GithubRepo.fromJson(Map<String, dynamic> json) {
    final updatedAtStr = json['updated_at'] as String;
    return GithubRepo(
      name: json['name'] as String,
      description: json['description'] as String?,
      stargazersCount: json['stargazers_count'] as int? ?? 0,
      language: json['language'] as String?,
      updatedAt: DateTime.parse(updatedAtStr),
      htmlUrl: json['html_url'] as String?,
      forksCount: json['forks_count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'stargazers_count': stargazersCount,
      'language': language,
      'updated_at': updatedAt.toIso8601String(),
      'html_url': htmlUrl,
      'forks_count': forksCount,
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GithubRepo &&
          runtimeType == other.runtimeType &&
          name == other.name &&
          updatedAt == other.updatedAt;

  @override
  int get hashCode => name.hashCode ^ updatedAt.hashCode;
}
