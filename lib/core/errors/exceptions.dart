class ServerException implements Exception {
  final String message;
  ServerException([this.message = 'An unexpected server error occurred.']);

  @override
  String toString() => message;
}

class NetworkException implements Exception {
  final String message;
  NetworkException([this.message = 'No internet connection. Please check your network.']);

  @override
  String toString() => message;
}

class UserNotFoundException implements Exception {
  final String message;
  UserNotFoundException([this.message = 'User not found. Please try another username.']);

  @override
  String toString() => message;
}

class RateLimitException implements Exception {
  final String message;
  RateLimitException([this.message = 'GitHub API rate limit exceeded. Please try again later.']);

  @override
  String toString() => message;
}
